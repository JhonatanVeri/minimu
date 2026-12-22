// Falla si algún idioma no tiene exactamente las mismas claves que es.json.
import { readFileSync, readdirSync } from 'node:fs'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'

const dir = join(dirname(fileURLToPath(import.meta.url)), '..', 'messages')
const flat = (o, p = '') =>
  Object.entries(o).flatMap(([k, v]) =>
    v && typeof v === 'object' ? flat(v, `${p}${k}.`) : [`${p}${k}`])
const load = (f) => new Set(flat(JSON.parse(readFileSync(join(dir, f), 'utf8'))))

const base = load('es.json')
let bad = 0
for (const f of readdirSync(dir).filter((x) => x.endsWith('.json') && x !== 'es.json')) {
  const keys = load(f)
  const missing = [...base].filter((k) => !keys.has(k))
  const extra = [...keys].filter((k) => !base.has(k))
  if (missing.length || extra.length) {
    bad++
    console.error(`${f}: faltan [${missing.join(', ')}] sobran [${extra.join(', ')}]`)
  }
}
if (bad) process.exit(1)
console.log(`i18n OK (${base.size} claves × ${readdirSync(dir).length} idiomas)`)
