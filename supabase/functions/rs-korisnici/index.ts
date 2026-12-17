// Raspored sedenja – upravljanje korisnicima (samo za administratore iz tabele rs_admins).
// Radi u Supabase projektu Kviz arene. Ključ sa punim pravima (service role) postoji samo na serveru.
import { createClient } from "npm:@supabase/supabase-js@2.45.4";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const json = (b: unknown, s = 200) =>
  new Response(JSON.stringify(b), { status: s, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Nedozvoljen zahtev." }, 405);
  try {
    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const token = (req.headers.get("Authorization") || "").replace(/^Bearer\s+/i, "");
    const { data: ud, error: ue } = await admin.auth.getUser(token);
    if (ue || !ud?.user) return json({ error: "Nisi prijavljen/a." }, 401);
    const me = ud.user;
    const { data: adm } = await admin.from("rs_admins").select("user_id").eq("user_id", me.id).maybeSingle();
    if (!adm) return json({ error: "Samo administrator može da upravlja korisnicima." }, 403);

    const body = await req.json().catch(() => ({}));
    const action = String(body.action || "");
    const email = String(body.email || "").trim().toLowerCase();
    const password = String(body.password || "");
    const name = String(body.name || "").trim().slice(0, 80);
    const id = String(body.id || "");

    const ownUser = async (uid: string) => {
      const { data } = await admin.from("rs_users").select("user_id").eq("user_id", uid).maybeSingle();
      return !!data;
    };

    if (action === "list") {
      const { data, error } = await admin.from("rs_users").select("user_id,email,name,created_at").order("created_at");
      if (error) throw error;
      return json({ users: data });
    }
    if (action === "create") {
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return json({ error: "E-mail nije ispravan." }, 400);
      if (password.length < 8) return json({ error: "Lozinka mora imati bar 8 znakova." }, 400);
      const { data, error } = await admin.auth.admin.createUser({
        email, password, email_confirm: true, user_metadata: { name, app: "rasporedsed" },
      });
      if (error) {
        const m = /already|registered|exists/i.test(error.message)
          ? "Korisnik sa tim e-mailom već postoji – neka se prijavi svojom lozinkom."
          : error.message;
        return json({ error: m }, 400);
      }
      const { error: ie } = await admin.from("rs_users").insert({ user_id: data.user!.id, email, name, created_by: me.id });
      if (ie) throw ie;
      return json({ ok: true });
    }
    if (action === "password") {
      if (password.length < 8) return json({ error: "Lozinka mora imati bar 8 znakova." }, 400);
      if (!(await ownUser(id))) return json({ error: "Taj korisnik nije na spisku." }, 404);
      const { error } = await admin.auth.admin.updateUserById(id, { password });
      if (error) throw error;
      return json({ ok: true });
    }
    if (action === "delete") {
      if (id === me.id) return json({ error: "Ne možeš obrisati sebe." }, 400);
      if (!(await ownUser(id))) return json({ error: "Taj korisnik nije na spisku." }, 404);
      const { error } = await admin.auth.admin.deleteUser(id);
      if (error) throw error;
      return json({ ok: true });
    }
    return json({ error: "Nepoznata radnja." }, 400);
  } catch (e) {
    return json({ error: "Greška na serveru: " + ((e as Error)?.message || String(e)) }, 500);
  }
});
