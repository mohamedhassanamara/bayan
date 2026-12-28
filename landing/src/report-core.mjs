// The report format, shared by the page, its tests and (in Dart) the app.
export const FIELDS = ['text', 'tajweed', 'translation', 'meaning', 'words', 'benefits', 'surah', 'audio', 'similar', 'exercise'];
export const LIMITS = { textMin: 5, text: 2000, fix: 1000, source: 500, contact: 200 };

export async function reportId({ surah = '', ayah = '', field = '', part = '', text }) {
  const s = [surah, ayah, field, part ?? '', text.trim().toLowerCase().replace(/\s+/g, ' ')].join('|');
  const h = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s));
  return [...new Uint8Array(h)].map((b) => b.toString(16).padStart(2, '0')).join('').slice(0, 40);
}

export function newReference() {
  const c = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
  return 'B-' + [...crypto.getRandomValues(new Uint8Array(6))].map((b) => c[b % 32]).join('');
}

/** null when fine, else 'short' or 'long'. */
export function problem(r) {
  if (r.text.trim().length < LIMITS.textMin) return 'short';
  if (['text', 'fix', 'source', 'contact'].some((k) => (r[k] ?? '').length > LIMITS[k])) return 'long';
  return null;
}

/** A Firestore commit that can only create. */
export async function commitBody(project, r) {
  const s = (v) => ({ stringValue: String(v) });
  const i = (v) => ({ integerValue: String(v) });
  const fields = { ref: s(r.ref), kind: s(r.field ? 'content' : 'app'), lang: s(r.lang), content: i(r.content), via: s('web'), text: s(r.text.trim()) };
  if (r.app) fields.app = s(r.app);
  if (r.field) Object.assign(fields, { surah: i(r.surah), ayah: i(r.ayah), field: s(r.field) });
  for (const k of ['part', 'work', 'sum']) if (r.field && r[k]) fields[k] = s(r[k]);
  for (const k of ['fix', 'source', 'contact']) if (r[k]?.trim()) fields[k] = s(r[k].trim());
  return {
    writes: [{
      update: { name: `projects/${project}/databases/(default)/documents/reports/${await reportId(r)}`, fields },
      currentDocument: { exists: false },
      updateTransforms: [{ fieldPath: 'at', setToServerValue: 'REQUEST_TIME' }],
    }],
  };
}
