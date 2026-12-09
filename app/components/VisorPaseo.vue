<script setup lang="ts">
// Solo en cliente (la página lo envuelve en <ClientOnly>). Paseo en primera persona por un modelo exportado de Blender (modelos/<slug>/web/, ver
// modelos/_comun/exporta_web.py): ratón para mirar, WASD para andar, choca con paredes y muebles
// y pisa los suelos (escalones bajos incluidos). El sol sale del propio cielo HDR.
import * as THREE from 'three'
import { GLTFLoader } from 'three/examples/jsm/loaders/GLTFLoader.js'
import { HDRLoader } from 'three/examples/jsm/loaders/HDRLoader.js'
import { PointerLockControls } from 'three/examples/jsm/controls/PointerLockControls.js'
import { acceleratedRaycast, computeBoundsTree, disposeBoundsTree } from 'three-mesh-bvh'

interface Visor {
  glb: string
  cielo: string | null
  sol: { dir: [number, number, number], elevacion: number } | null
  ojos: number
  inicio: { pos: [number, number, number], mira: [number, number, number] }
}

const props = defineProps<{ slug: string }>()

const VELOCIDAD = 1.4 // m/s, como el Walk Navigation de Blender
const CORRER = 2.2 // con Mayús
const RADIO = 0.25 // lo que ocupa el cuerpo: no se acerca más a una pared
const ESCALON = 0.45 // lo más alto que se sube sin saltar
const GRAVEDAD = 9.8
// El glTF trae los W de Blender como candelas (×683/4π): tal cual queman la imagen. ×π/683 da en
// three.js la misma luz que se ve en Blender.
const LUZ_INTERIOR = Math.PI / 683
const CIELO = 0.55 // luz ambiente del cielo (sin oclusión: más alta aclara de más los rincones)

const contenedor = ref<HTMLDivElement>()
const progreso = ref(0)
const error = ref<string | null>(null)
const listo = ref(false)
const paseando = ref(false)
const fps = ref(0)
const escala = ref(1) // resolución de dibujo: baja sola si no llega a 30 fps
const sinGrafica = ref(false) // el navegador dibuja por software (sin tarjeta gráfica)

// Ajustes del visor, guardados en este navegador
interface Ajustes {
  fov: number // campo de visión vertical, en grados
  sombras: boolean // sombras del sol
  brillo: number // exposición
  luces: number // intensidad de los plafones
  resolucion: 'auto' | '1' | '0.75' | '0.5'
}
const AJUSTES: Ajustes = { fov: 65, sombras: true, brillo: 1, luces: 1, resolucion: 'auto' }
const CLAVE_AJUSTES = 'ser-propietario:visor'
const ajustes = reactive<Ajustes>({ ...AJUSTES })
const resoluciones = [
  { label: 'Auto', value: 'auto' },
  { label: '100 %', value: '1' },
  { label: '75 %', value: '0.75' },
  { label: '50 %', value: '0.5' }
]
let aplica = () => {}
watch(ajustes, () => {
  localStorage.setItem(CLAVE_AJUSTES, JSON.stringify(ajustes))
  aplica()
})
const restablece = () => Object.assign(ajustes, AJUSTES)

// chrome:// no se puede abrir desde un enlace: se copia para pegarlo en la barra de direcciones
const toast = useToast()
async function copiaAjusteChrome() {
  await navigator.clipboard.writeText('chrome://settings/system')
  toast.add({ title: 'Copiado', description: 'Pégalo en la barra de direcciones de Chrome.', icon: 'i-lucide-clipboard-check' })
}

THREE.BufferGeometry.prototype.computeBoundsTree = computeBoundsTree
THREE.BufferGeometry.prototype.disposeBoundsTree = disposeBoundsTree
THREE.Mesh.prototype.raycast = acceleratedRaycast

let parar = () => {}

function grupoDe(o: THREE.Object3D | null): string | undefined {
  for (; o; o = o.parent) if (o.userData.grupo) return o.userData.grupo as string
}

onMounted(async () => {
  try {
    Object.assign(ajustes, JSON.parse(localStorage.getItem(CLAVE_AJUSTES) ?? '{}'))
  } catch { /* ajustes corruptos: se quedan los de serie */ }
  const el = contenedor.value!
  const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' })
  const ratioMax = Math.min(window.devicePixelRatio, 1.5)
  renderer.setPixelRatio(ratioMax)
  const gl = renderer.getContext()
  const info = gl.getExtension('WEBGL_debug_renderer_info')
  const gpu = info ? String(gl.getParameter(info.UNMASKED_RENDERER_WEBGL)) : ''
  sinGrafica.value = /SwiftShader|Basic Render|llvmpipe|Software/i.test(gpu)
  renderer.setSize(el.clientWidth, el.clientHeight)
  renderer.toneMapping = THREE.AgXToneMapping // el mismo que Blender
  renderer.shadowMap.enabled = true
  renderer.shadowMap.type = THREE.PCFSoftShadowMap
  renderer.shadowMap.autoUpdate = false // nada se mueve: la sombra del sol se calcula una vez
  el.appendChild(renderer.domElement)

  const scene = new THREE.Scene()
  const camera = new THREE.PerspectiveCamera(65, el.clientWidth / el.clientHeight, 0.05, 300)
  const controls = new PointerLockControls(camera, renderer.domElement)
  controls.addEventListener('lock', () => (paseando.value = true))
  controls.addEventListener('unlock', () => (paseando.value = false))

  const teclas = new Set<string>()
  const abajo = (e: KeyboardEvent) => teclas.add(e.code)
  const arriba = (e: KeyboardEvent) => teclas.delete(e.code)
  window.addEventListener('keydown', abajo)
  window.addEventListener('keyup', arriba)
  window.addEventListener('blur', () => teclas.clear())

  const ro = new ResizeObserver(() => {
    camera.aspect = el.clientWidth / el.clientHeight
    camera.updateProjectionMatrix()
    renderer.setSize(el.clientWidth, el.clientHeight)
  })
  ro.observe(el)

  let raf = 0
  parar = () => {
    cancelAnimationFrame(raf)
    ro.disconnect()
    window.removeEventListener('keydown', abajo)
    window.removeEventListener('keyup', arriba)
    controls.dispose()
    scene.traverse((o) => {
      if (o instanceof THREE.Mesh) {
        o.geometry.disposeBoundsTree?.()
        o.geometry.dispose()
      }
    })
    renderer.dispose()
    renderer.domElement.remove()
  }

  // ---- carga
  const base = `/api/modelos/${props.slug}/web`
  let visor: Visor
  try {
    visor = await $fetch<Visor>(`${base}/visor.json`)
  } catch {
    error.value = 'Este modelo aún no está exportado para la web.'
    return
  }
  const pesos = { glb: 0, cielo: visor.cielo ? 0 : 1 }
  const avanza = () => (progreso.value = Math.round(((pesos.glb * 0.85) + (pesos.cielo * 0.15)) * 100))
  try {
    const [gltf, cielo] = await Promise.all([
      new GLTFLoader().loadAsync(`${base}/${visor.glb}`, (e) => {
        pesos.glb = e.total ? e.loaded / e.total : 0
        avanza()
      }),
      visor.cielo
        ? new HDRLoader().loadAsync(`${base}/${visor.cielo}`).then((t) => {
            pesos.cielo = 1
            avanza()
            return t
          })
        : Promise.resolve(null)
    ])
    if (cielo) {
      cielo.mapping = THREE.EquirectangularReflectionMapping
      scene.background = cielo
      scene.environment = cielo
      scene.environmentIntensity = CIELO
    } else {
      scene.background = new THREE.Color(0xbcd3ee)
      scene.add(new THREE.HemisphereLight(0xffffff, 0x888877, 1.2))
    }

    // ---- escena: sombras, luces y lo que se pisa o con lo que se choca
    const suelos: THREE.Object3D[] = []
    const obstaculos: THREE.Object3D[] = []
    const plafones: THREE.Light[] = []
    gltf.scene.traverse((o) => {
      if (o instanceof THREE.Mesh) {
        const mats = Array.isArray(o.material) ? o.material : [o.material]
        const transparente = mats.some(m => m.transparent)
        o.castShadow = !transparente
        o.receiveShadow = true
        o.geometry.computeBoundsTree()
        const g = grupoDe(o)
        if (g === 'Suelos') suelos.push(o)
        // Los cristales no frenan (balconeras y correderas se pasan como abiertas); salir por una
        // barandilla tampoco se puede, porque nunca se anda fuera de un suelo.
        else if (!transparente && (g === 'Estructura' || g === 'Carpinteria' || g === 'Mobiliario')) obstaculos.push(o)
      } else if (o instanceof THREE.PointLight || o instanceof THREE.SpotLight) {
        o.intensity *= LUZ_INTERIOR
        o.userData.base = o.intensity
        o.castShadow = false
        plafones.push(o)
      }
    })
    scene.add(gltf.scene)

    const caja = new THREE.Box3().setFromObject(gltf.scene)
    const centro = caja.getCenter(new THREE.Vector3())
    const radio = caja.getSize(new THREE.Vector3()).length() / 2
    let sol: THREE.DirectionalLight | null = null
    if (visor.sol) {
      sol = new THREE.DirectionalLight(0xfff1e0, 3.0)
      sol.position.copy(centro).addScaledVector(new THREE.Vector3(...visor.sol.dir), radio + 10)
      sol.target.position.copy(centro)
      sol.castShadow = true
      sol.shadow.mapSize.set(4096, 4096)
      Object.assign(sol.shadow.camera, { left: -radio, right: radio, top: radio, bottom: -radio, near: 1, far: 2 * radio + 20 })
      sol.shadow.bias = -0.0004
      sol.shadow.normalBias = 0.03
      scene.add(sol, sol.target)
      renderer.shadowMap.needsUpdate = true
    }

    // ---- paseo
    const pies = new THREE.Vector3(...visor.inicio.pos)
    camera.position.set(pies.x, pies.y + visor.ojos, pies.z)
    camera.lookAt(new THREE.Vector3(...visor.inicio.mira))
    let caida = 0
    const rayo = new THREE.Raycaster()
    rayo.firstHitOnly = true
    const abajoV = new THREE.Vector3(0, -1, 0)
    const delante = new THREE.Vector3()
    const lado = new THREE.Vector3()
    const paso = new THREE.Vector3()

    const sueloBajo = (x: number, z: number, desde: number): number | null => {
      rayo.set(new THREE.Vector3(x, desde + ESCALON, z), abajoV)
      rayo.far = ESCALON + 4
      return rayo.intersectObjects(suelos, false)[0]?.point.y ?? null
    }
    // Cuánto se puede avanzar en un eje antes de quedarse a RADIO de algo (a la altura de rodilla y pecho)
    const libre = (dir: THREE.Vector3, dist: number): number => {
      let max = dist
      for (const h of [0.35, 1.2]) {
        rayo.set(new THREE.Vector3(pies.x, pies.y + h, pies.z), dir)
        rayo.far = dist + RADIO
        const d = rayo.intersectObjects(obstaculos, false)[0]?.distance
        if (d !== undefined) max = Math.min(max, Math.max(0, d - RADIO))
      }
      return max
    }

    // Solo en desarrollo: para probar el paseo sin capturar el ratón (pointer lock)
    let forzado = false
    if (import.meta.dev) {
      Object.assign(window, { __visor: { scene, renderer, camera, teclas, anda: (v: boolean) => (forzado = v) } })
    }

    aplica = () => {
      camera.fov = ajustes.fov
      camera.updateProjectionMatrix()
      renderer.toneMappingExposure = ajustes.brillo
      for (const l of plafones) l.intensity = (l.userData.base as number) * ajustes.luces
      if (sol && sol.castShadow !== ajustes.sombras) {
        sol.castShadow = ajustes.sombras
        renderer.shadowMap.needsUpdate = true
      }
      if (ajustes.resolucion !== 'auto') escala.value = Number(ajustes.resolucion)
      renderer.setPixelRatio(ratioMax * escala.value)
    }
    aplica()

    const reloj = new THREE.Clock()
    let frames = 0
    let tFps = 0
    listo.value = true
    const bucle = () => {
      raf = requestAnimationFrame(bucle)
      const dt = Math.min(reloj.getDelta(), 0.05)
      frames++
      tFps += dt
      if (tFps >= 0.5) {
        fps.value = Math.round(frames / tFps)
        // calidad adaptable: por debajo de 30 fps baja la resolución (hasta la mitad); con margen, la sube
        const antes = escala.value
        if (ajustes.resolucion === 'auto') {
          if (fps.value < 30 && escala.value > 0.5) escala.value = Math.max(0.5, escala.value - 0.15)
          else if (fps.value > 55 && escala.value < 1) escala.value = Math.min(1, escala.value + 0.1)
        }
        if (escala.value !== antes) renderer.setPixelRatio(ratioMax * escala.value)
        frames = 0
        tFps = 0
      }
      if (controls.isLocked || forzado) {
        camera.getWorldDirection(delante).setY(0).normalize()
        lado.crossVectors(delante, camera.up).normalize()
        paso.set(0, 0, 0)
        if (teclas.has('KeyW') || teclas.has('ArrowUp')) paso.add(delante)
        if (teclas.has('KeyS') || teclas.has('ArrowDown')) paso.sub(delante)
        if (teclas.has('KeyD') || teclas.has('ArrowRight')) paso.add(lado)
        if (teclas.has('KeyA') || teclas.has('ArrowLeft')) paso.sub(lado)
        if (paso.lengthSq() > 0) {
          const v = VELOCIDAD * (teclas.has('ShiftLeft') || teclas.has('ShiftRight') ? CORRER : 1)
          paso.normalize().multiplyScalar(v * dt)
          // ejes por separado: así se desliza a lo largo de una pared en vez de pararse en seco
          for (const eje of ['x', 'z'] as const) {
            const d = paso[eje]
            if (!d) continue
            const dir = new THREE.Vector3(eje === 'x' ? Math.sign(d) : 0, 0, eje === 'z' ? Math.sign(d) : 0)
            const avance = Math.sign(d) * libre(dir, Math.abs(d))
            const nx = eje === 'x' ? pies.x + avance : pies.x
            const nz = eje === 'z' ? pies.z + avance : pies.z
            if (sueloBajo(nx, nz, pies.y) !== null) pies[eje] += avance // no salir de la vivienda
          }
        }
      }
      // pisar el suelo: subir escalones bajos al momento, caer con gravedad
      const s = sueloBajo(pies.x, pies.z, pies.y)
      if (s !== null) {
        if (s >= pies.y) {
          pies.y = s
          caida = 0
        } else {
          caida += GRAVEDAD * dt
          pies.y = Math.max(s, pies.y - caida * dt)
        }
      }
      camera.position.set(pies.x, pies.y + visor.ojos, pies.z)
      renderer.render(scene, camera)
    }
    bucle()
  } catch (e) {
    error.value = `No se pudo cargar el modelo: ${(e as Error).message}`
  }

  entrar.value = () => controls.lock()
})

const entrar = ref<() => void>(() => {})
onBeforeUnmount(() => parar())
</script>

<template>
  <div class="relative size-full overflow-hidden bg-black">
    <div
      ref="contenedor"
      class="absolute inset-0"
    />

    <div
      v-if="error"
      class="absolute inset-0 flex items-center justify-center p-6 text-center text-white"
    >
      {{ error }}
    </div>

    <div
      v-else-if="!listo"
      class="absolute inset-0 flex flex-col items-center justify-center gap-3 text-white"
    >
      <UIcon
        name="i-lucide-loader-circle"
        class="size-8 animate-spin"
      />
      <p>Cargando el modelo… {{ progreso }} %</p>
    </div>

    <button
      v-else-if="!paseando"
      type="button"
      class="absolute inset-0 flex cursor-pointer flex-col items-center justify-center gap-4 bg-black/45 text-white"
      @click="entrar()"
    >
      <span class="flex items-center gap-2 text-xl font-semibold">
        <UIcon
          name="i-lucide-footprints"
          class="size-6"
        />
        Haz clic para pasear
      </span>
      <span class="grid grid-cols-[auto_auto] gap-x-4 gap-y-1 text-left text-sm text-white/85">
        <kbd class="font-mono">W A S D · flechas</kbd><span>andar</span>
        <kbd class="font-mono">ratón</kbd><span>mirar</span>
        <kbd class="font-mono">Mayús</kbd><span>ir más rápido</span>
        <kbd class="font-mono">Esc</kbd><span>soltar el ratón</span>
      </span>
    </button>

    <UPopover
      v-if="listo && !paseando"
      :content="{ align: 'end' }"
    >
      <UButton
        icon="i-lucide-settings-2"
        label="Ajustes"
        color="neutral"
        variant="solid"
        size="sm"
        class="absolute top-2 right-2 z-10"
      />
      <template #content>
        <div class="flex w-72 flex-col gap-4 p-4">
          <UFormField :label="`Campo de visión · ${ajustes.fov}°`">
            <USlider
              v-model="ajustes.fov"
              :min="45"
              :max="95"
              :step="5"
            />
          </UFormField>
          <UFormField :label="`Brillo · ${Math.round(ajustes.brillo * 100)} %`">
            <USlider
              v-model="ajustes.brillo"
              :min="0.5"
              :max="2"
              :step="0.05"
            />
          </UFormField>
          <UFormField :label="`Luces del techo · ${Math.round(ajustes.luces * 100)} %`">
            <USlider
              v-model="ajustes.luces"
              :min="0"
              :max="3"
              :step="0.1"
            />
          </UFormField>
          <USwitch
            v-model="ajustes.sombras"
            label="Sombras del sol"
          />
          <UFormField
            label="Resolución"
            help="«Auto» la baja sola si no llega a 30 fps."
          >
            <UTabs
              v-model="ajustes.resolucion"
              :items="resoluciones"
              :content="false"
              size="xs"
            />
          </UFormField>
          <div class="flex flex-col gap-1.5 border-t border-default pt-3 text-sm">
            <p class="flex items-center gap-1.5 font-medium">
              <UIcon
                :name="sinGrafica ? 'i-lucide-triangle-alert' : 'i-lucide-circle-check'"
                :class="sinGrafica ? 'text-warning' : 'text-success'"
              />
              {{ sinGrafica ? 'Sin tarjeta gráfica' : 'Tarjeta gráfica activa' }}
            </p>
            <p class="text-muted">
              Para que vaya fluido, Chrome tiene que usar la tarjeta gráfica: en
              <button
                type="button"
                class="font-mono text-highlighted underline hover:text-primary"
                title="Copiar"
                @click="copiaAjusteChrome"
              >
                chrome://settings/system
              </button>
              activa «Usar aceleración gráfica cuando esté disponible» y pulsa «Reiniciar».
            </p>
          </div>
          <UButton
            label="Valores de serie"
            icon="i-lucide-rotate-ccw"
            color="neutral"
            variant="ghost"
            size="sm"
            class="self-start"
            @click="restablece"
          />
        </div>
      </template>
    </UPopover>

    <div
      v-if="listo"
      class="pointer-events-none absolute right-2 bottom-2 rounded bg-black/50 px-2 py-0.5 font-mono text-xs text-white/80"
    >
      {{ fps }} fps<template v-if="escala < 1">
        · {{ Math.round(escala * 100) }} % resolución
      </template>
    </div>
    <div
      v-if="listo && sinGrafica"
      class="absolute top-2 left-1/2 max-w-xl -translate-x-1/2 rounded bg-warning/90 px-3 py-2 text-center text-sm text-black"
    >
      Tu navegador está dibujando sin la tarjeta gráfica, por eso va lento. En Chrome: Configuración →
      Sistema → «Usar aceleración gráfica cuando esté disponible», y reinícialo.
    </div>
    <div
      v-if="paseando"
      class="pointer-events-none absolute top-1/2 left-1/2 size-1.5 -translate-1/2 rounded-full bg-white/70"
    />
  </div>
</template>
