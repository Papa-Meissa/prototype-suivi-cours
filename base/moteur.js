// The few Supabase calls the pages use (REST filters, functions, sign-in), answered by a throwaway Postgres (PGlite) with the real rules.
// Shared by serveur-local.mjs (Node) and the prototype (browser). Invented accounts, any password.
export const id = n => `00000000-0000-4000-8000-${String(n).padStart(12, "0")}`;
export const comptes = { admin: 1, programmation: 2, assistant: 3, direction: 4 };
export const FICHIERS = ["schema.sql", "migration-2026-12-22-trois-espaces.sql", "migration-2026-12-22-programmation-auto.sql", "migration-2026-12-23-cumuls.sql", "migration-2026-12-23-volume-commun.sql", "migration-2026-12-23-classes-etudiant.sql", "migration-2026-12-23-fichiers.sql"];
export const noms = {};                                                  // account name shown, "Test <account>" by default
export async function creerBase(db, scripts) {
  await db.exec(`create role anon; create role authenticated; create role service_role; create schema auth; grant usage on schema auth to anon, authenticated;
  create table auth.users (id uuid primary key, email text, raw_user_meta_data jsonb default '{}');
  create function auth.uid() returns uuid language sql stable as $$ select nullif(current_setting('test.uid', true), '')::uuid $$;
  create schema storage; grant usage on schema storage to anon, authenticated;
  create table storage.buckets (id text primary key, name text, public boolean, file_size_limit bigint, allowed_mime_types text[]);
  create table storage.objects (id uuid primary key default gen_random_uuid(), bucket_id text references storage.buckets, name text, unique (bucket_id, name));
  alter table storage.objects enable row level security; grant select, insert, update, delete on storage.objects to anon, authenticated;
  create function storage.allow_only_operation(o text) returns boolean language sql stable as $$ select coalesce(current_setting('storage.operation', true) = o, false) $$;`);
  for (const s of scripts) await db.exec(s);
  for (const [k, n] of Object.entries(comptes)) await db.query("insert into auth.users values ($1,$2,$3)", [id(n), k + "@test.localhost", { nom: noms[k] || "Test " + k }]);
  await db.exec("update profils set role=upper(split_part(email,'@',1)) where role<>'ADMIN'");
}

export async function serveur(db) {
const types = (await db.query("select oid::int, typname from pg_type")).rows, parsers = {};
for (const { oid, typname } of types) { if (["date", "time", "timestamptz"].includes(typname)) parsers[oid] = v => v; if (typname === "numeric") parsers[oid] = Number; }
let file = Promise.resolve();                                            // one connection: one request at a time
const seul = f => (file = file.then(f, f));
async function requete(uid, q, p = []) {
  await db.exec(`set test.uid='${uid}'; set role ${uid ? "authenticated" : "anon"};`);
  try { return (await db.query(q, p, { parsers })).rows; } finally { await db.exec("reset role; set test.uid='';"); }
}
const nom = s => { if (!/^[a-z_]+$/.test(s)) throw new Error("nom " + s); return `"${s}"`; }, cle = { modules: "module_id", profs: "prof_id", salles: "salle_id" };
function colonnes(sel, t) {
  return (sel || "*").match(/[a-z_]+\([^)]*\)|[^,()\s]+/g).map(c => {
    const m = c.match(/^([a-z_]+)\(([^)]*)\)$/);
    if (m) return `(select row_to_json(j) from (select ${m[2].split(",").map(x => nom(x.trim())).join(",")} from ${nom(m[1])} e where e.id=${t}.${cle[m[1]]}) j) as ${nom(m[1])}`;
    return c === "*" ? `${t}.*` : `${t}.${nom(c)}`;
  }).join(",");
}
const horsFiltre = ["select", "order", "limit", "offset", "on_conflict", "columns"], signes = { eq: "=", gte: ">=", lte: "<=" };
function filtre(u, t) {
  const p = [], w = [];
  for (const [k, v] of u.searchParams) {
    if (horsFiltre.includes(k)) continue;
    const [, op, x] = v.match(/^(not\.is|[a-z]+)\.(.*)$/s), c = `${t}.${nom(k)}`;
    if (op === "in") { p.push(x.slice(1, -1).split(",").map(y => y.replaceAll('"', ""))); w.push(`${c}::text = any($${p.length}::text[])`); }
    else if (op === "not.is") w.push(`${c} is not null`);
    else { p.push(x); w.push(`${c} ${signes[op]} $${p.length}`); }
  }
  return [w.length ? " where " + w.join(" and ") : "", p];
}
async function rest(req, u, corps, uid) {
  const chemin = u.pathname.slice(9), pref = req.headers.prefer || "", sel = u.searchParams.get("select");
  if (chemin.startsWith("rpc/")) {
    const e = Object.entries(corps || {}), args = e.map(([k], i) => `${nom(k)} => $${i + 1}`).join(",");
    return (await requete(uid, `select ${nom(chemin.slice(4))}(${args}) as r`, e.map(x => x[1])))[0].r;
  }
  const t = nom(chemin), [w, p] = filtre(u, t), ret = pref.includes("return=representation") ? " returning " + colonnes(sel, t) : "";
  if (req.method === "GET") {
    const o = u.searchParams.getAll("order").join(",").split(",").filter(Boolean).map(x => { const [c, sens] = x.split("."); return nom(c) + (sens === "desc" ? " desc" : ""); }).join(",");
    return requete(uid, `select ${colonnes(sel, t)} from ${t}${w}${o ? " order by " + o : ""} limit ${+u.searchParams.get("limit") || 1000} offset ${+u.searchParams.get("offset") || 0}`, p);
  }
  if (req.method === "DELETE") return requete(uid, `delete from ${t}${w}${ret}`, p);
  if (req.method === "PATCH") {
    const e = Object.entries(corps), maj = e.map(([k], i) => `${nom(k)}=$${p.length + i + 1}`).join(",");
    return requete(uid, `update ${t} set ${maj}${w}${ret}`, [...p, ...e.map(x => x[1])]);
  }
  const l = [].concat(corps), cs = [...new Set(l.flatMap(Object.keys))], v = [], on = u.searchParams.get("on_conflict");
  const vals = l.map(r => `(${cs.map(c => r[c] === undefined ? "default" : `$${v.push(r[c])}`).join(",")})`).join(",");
  const suite = pref.includes("ignore-duplicates") ? "nothing" : "update set " + cs.map(c => `${nom(c)}=excluded.${nom(c)}`).join(",");
  return requete(uid, `insert into ${t} (${cs.map(nom).join(",")}) values ${vals}${on ? ` on conflict (${on.split(",").map(nom).join(",")}) do ${suite}` : ""}${ret}`, v);
}

const b64 = o => btoa(JSON.stringify(o)).replaceAll("+", "-").replaceAll("/", "_").replaceAll("=", "");
const lire = t => { try { return JSON.parse(atob(t.split(".")[1].replaceAll("-", "+").replaceAll("_", "/"))).sub; } catch { return ""; } };
function session(email) {
  const n = comptes[(email || "").split("@")[0]]; if (!n) return null;
  const exp = Math.floor(Date.now() / 1000) + 86400, user = { id: id(n), aud: "authenticated", email };
  return { access_token: `${b64({ alg: "HS256", typ: "JWT" })}.${b64({ sub: id(n), exp, role: "authenticated" })}.x`, token_type: "bearer", expires_in: 86400, expires_at: exp, refresh_token: "x", user };
}
// files: rows follow the real rules, contents stay in memory
const fichiers = new Map();
async function stockage(methode, u, corps, uid) {
  if (methode === "DELETE") return seul(async () => {
    await db.exec("set storage.operation='object.delete_many'");
    try { const l = await requete(uid, "delete from storage.objects where bucket_id='documents' and name = any($1::text[]) returning name", [corps.prefixes]); l.forEach(x => fichiers.delete(x.name)); return l; } finally { await db.exec("set storage.operation=''"); }
  });
  const chemin = decodeURIComponent(u.pathname.split("/").pop()), f = [...corps.values()].find(x => typeof x !== "string");
  await seul(() => requete(uid, "insert into storage.objects (bucket_id, name) values ('documents', $1)", [chemin]));
  fichiers.set(chemin, f); return { Key: "documents/" + chemin };
}
// u : URL ; h : request headers in lower case ; corps : parsed body. Returns [status, body], or null when it is not a Supabase address.
async function repondre(methode, u, h, corps) {
  if (u.pathname === "/auth/v1/token") { const s = session(corps.email); return s ? [200, s] : [400, { message: "Invalid login credentials" }]; }
  if (u.pathname === "/auth/v1/logout") return [204];
  if (u.pathname.startsWith("/storage/v1/object/documents")) {
    try { return [200, await stockage(methode, u, corps, lire(h.authorization || ""))]; } catch (e) { return [400, { statusCode: "403", error: "Unauthorized", message: e.message }]; }
  }
  if (!u.pathname.startsWith("/rest/v1/")) return null;
  try {
    let r = await seul(() => rest({ method: methode, headers: h }, u, corps, lire(h.authorization || "")));
    if ((h.accept || "").includes("pgrst.object")) { if (r.length !== 1) return [406, { code: "PGRST116", message: "0 rows" }]; r = r[0]; }
    return [200, r];
  } catch (e) { console.log(methode, u.pathname + u.search, e.message); return [400, { code: e.code, message: e.message }]; }
}
return { repondre, session, fichiers };
}
