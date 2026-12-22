// @ts-nocheck
// =============================================================
//  SynApps · MySynapse — Edge Function « frais-notifie »
//  Supabase > Edge Functions > Deploy a new function > Via Editor
//  Nom : frais-notifie · coller tout ce fichier · Deploy.
//  (Laisser « Verify JWT » activé : seules les personnes connectées peuvent l'utiliser.)
//  Secret à ajouter (Edge Functions > Secrets) : BREVO_API_KEY = une clé API Brevo
//  (Brevo > SMTP & API > Clés API ; ce n'est pas la clé SMTP).
//
//  Reçoit { demandes: [id, …] } après un envoi, une décision ou un versement, et prévient par e-mail :
//  l'administrateur quand une demande arrive, le salarié quand sa demande avance.
//  Reçoit aussi { documents: [id, …] } après un dépôt : le salarié apprend qu'un document l'attend,
//  sans montant, sans pièce jointe et sans dire lequel.
//  Le texte vient de la base, jamais de la page ; chaque changement n'est annoncé qu'une fois
//  (colonne a_notifier). Réponse : { envoyes } ou { error }.
// =============================================================
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};
const reply = (data: unknown) =>
  new Response(JSON.stringify(data), { headers: { ...CORS, 'Content-Type': 'application/json; charset=utf-8' } });

const EXPEDITEUR = { name: 'Synapsium Compta', email: 'compta@synapsium.com' };   // vraie boîte : les réponses y arrivent. À déclarer dans Brevo > Expéditeurs
const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i;
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const eur = (n) => new Intl.NumberFormat('fr-FR', { style: 'currency', currency: 'EUR' }).format(Number(n) || 0);
const jour = (d) => new Intl.DateTimeFormat('fr-FR', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' }).format(new Date(d + 'T00:00:00Z'));
const mois = (d) => new Intl.DateTimeFormat('fr-FR', { month: 'long', year: 'numeric', timeZone: 'UTC' }).format(new Date(d + 'T00:00:00Z'));
const nom = (d) => d.type === 'km' ? `Frais km de ${mois(d.mois)}` : 'Note de frais';

// adresse de l'app : production, ou version test d'où vient l'appel
function adresse(req) {
  const o = req.headers.get('origin') || '';
  return (/^https:\/\/([a-z0-9-]+\.)?synapps-bhl\.pages\.dev$/.test(o) ? o : 'https://app.synapsium.com') + '/rh/';
}

function message(d, lien) {
  const titre = nom(d), qui = `${d.m.prenom} ${d.m.nom}`.trim() || d.m.email, total = eur(d.total);
  const com = d.commentaire ? `<p style="background:#FFF0D9;border-radius:8px;padding:12px"><b>Commentaire :</b> ${esc(d.commentaire).replace(/\n/g, '<br>')}</p>` : '';
  const textes = {
    envoyee: [`${qui} : ${titre.toLowerCase()}, ${total}`, `${esc(qui)} vient d’envoyer une demande : <b>${esc(titre)}</b>, <b>${total}</b>.`, 'Voir la demande'],
    validee: [`${titre} validée : ${total}`, `Votre demande « ${esc(titre)} » de <b>${total}</b> est validée. Le versement va suivre.`, 'Voir ma demande'],
    a_corriger: [`${titre} : une correction est demandée`, `Votre demande « ${esc(titre)} » de <b>${total}</b> est à corriger, puis à renvoyer.`, 'Corriger ma demande'],
    refusee: [`${titre} refusée`, `Votre demande « ${esc(titre)} » de <b>${total}</b> n’a pas été acceptée.`, 'Voir ma demande'],
  }[d.statut];
  return textes && { sujet: textes[0], html: page(`<p>${textes[1]}</p>${com}`, textes[2], `${lien}#/demande/${d.id}`) };
}
const page = (corps, bouton, lien) => `<div style="font-family:Arial,sans-serif;font-size:16px;line-height:1.5;color:#1E2230;max-width:520px">
<p>Bonjour,</p>${corps}<p style="margin:24px 0"><a href="${lien}" style="background:#4A45E8;color:#fff;text-decoration:none;padding:12px 20px;border-radius:8px;font-weight:bold">${bouton}</a></p>
<p style="color:#5B6072;font-size:13px">Message envoyé par MySynapse, l’espace salarié de Synapsium. Une question ? Répondez à cet e-mail.</p></div>`;

async function envoyer(cle, dest, sujet, html) {
  const r = await fetch('https://api.brevo.com/v3/smtp/email', {
    method: 'POST', signal: AbortSignal.timeout(10000),
    headers: { 'api-key': cle, 'content-type': 'application/json', accept: 'application/json' },
    body: JSON.stringify({ sender: EXPEDITEUR, to: dest.map((email) => ({ email })), subject: sujet, htmlContent: html }),
  });
  if (!r.ok) throw new Error('Brevo ' + r.status);
}

// un seul e-mail par salarié, quel que soit le nombre de documents déposés
async function annoncerDocuments(ids, moi, url, cle, lien) {
  const { data: vus, error: e1 } = await moi.from('frais_documents').select('id').in('id', ids);
  if (e1) throw e1;
  if (!vus?.length) return { envoyes: 0 };
  const base = createClient(url, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY'), { auth: { persistSession: false } });
  const { data: faits, error: e2 } = await base.from('frais_documents').update({ a_notifier: false })
    .in('id', vus.map((v) => v.id)).eq('a_notifier', true).select('id, membre, m:frais_membres(email, actif)');
  if (e2) throw e2;
  const par = new Map();
  for (const d of faits || []) if (d.m.actif) par.set(d.membre, [...(par.get(d.membre) || []), d]);
  let envoyes = 0, rates = 0;
  for (const ds of par.values()) {
    const n = ds.length, sujet = n > 1 ? 'De nouveaux documents sont disponibles' : 'Un nouveau document est disponible';
    try { await envoyer(cle, [ds[0].m.email], sujet, page(`<p>${n > 1 ? `${n} nouveaux documents confidentiels vous attendent` : 'Un nouveau document confidentiel vous attend'} dans votre espace MySynapse.</p>`, 'Voir mes documents', `${lien}#/documents`)); envoyes++; }
    catch (e) { rates++; console.error(String(e)); await base.from('frais_documents').update({ a_notifier: true }).in('id', ds.map((d) => d.id)); }
  }
  return rates ? { envoyes, error: 'Un e-mail n’est pas parti.' } : { envoyes };
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: CORS });
  try {
    const cle = Deno.env.get('BREVO_API_KEY');
    if (!cle) return reply({ error: 'La clé BREVO_API_KEY n’est pas installée.' });
    const corps = await req.json().catch(() => ({}));
    const uuids = (l) => [...new Set(Array.isArray(l) ? l : [])].filter((x) => UUID.test(String(x))).slice(0, 50);
    const ids = uuids(corps?.demandes), docs = uuids(corps?.documents);
    if (!ids.length && !docs.length) return reply({ error: 'Demande manquante.' });

    // 1. La personne connectée voit-elle ces demandes ? (règles RLS)
    const url = Deno.env.get('SUPABASE_URL');
    const moi = createClient(url, Deno.env.get('SUPABASE_ANON_KEY'), { global: { headers: { Authorization: req.headers.get('Authorization') || '' } }, auth: { persistSession: false } });
    if (docs.length) return reply(await annoncerDocuments(docs, moi, url, cle, adresse(req)));
    const { data: vues, error: e1 } = await moi.from('frais_demandes').select('id').in('id', ids);
    if (e1) throw e1;
    if (!vues?.length) return reply({ envoyes: 0 });

    // 2. On réserve les annonces à faire : un second appel n'en trouve plus
    const base = createClient(url, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY'), { auth: { persistSession: false } });
    const { data: faits, error: e2 } = await base.from('frais_demandes').update({ a_notifier: false })
      .in('id', vues.map((v) => v.id)).eq('a_notifier', true).select('*, m:frais_membres(prenom, nom, email, actif), v:frais_versements(verse_le, total)');
    if (e2) throw e2;

    const lien = adresse(req), courriers = [], parVersement = new Map();
    let admins = null;
    for (const d of faits || []) {
      if (d.statut === 'remboursee' && d.versement_id) { parVersement.set(d.versement_id, [...(parVersement.get(d.versement_id) || []), d]); continue; }
      const m = message(d, lien); if (!m) continue;
      if (d.statut === 'envoyee') {
        if (!admins) { const { data } = await base.from('frais_membres').select('email').eq('role', 'admin').eq('actif', true); admins = (data || []).map((a) => a.email); }
        courriers.push({ ids: [d.id], dest: admins, ...m });
      } else if (d.m.actif) courriers.push({ ids: [d.id], dest: [d.m.email], ...m });
    }
    for (const ds of parVersement.values()) if (ds[0].m.actif) courriers.push({
      ids: ds.map((d) => d.id), dest: [ds[0].m.email], sujet: `Remboursement de ${eur(ds[0].v.total)}`,
      html: page(`<p>Un versement de <b>${eur(ds[0].v.total)}</b> a été fait le ${jour(ds[0].v.verse_le)} pour :</p><ul>${ds.map((d) => `<li>${esc(nom(d))} : ${eur(d.total)}</li>`).join('')}</ul>`, 'Voir mes demandes', lien) });

    let envoyes = 0, rates = 0;
    for (const c of courriers) {
      if (!c.dest.length) continue;
      try { await envoyer(cle, c.dest, c.sujet, c.html); envoyes++; }
      catch (e) { rates++; console.error(String(e)); await base.from('frais_demandes').update({ a_notifier: true }).in('id', c.ids); }   // pourra être retenté
    }
    return reply(rates ? { envoyes, error: 'Un e-mail n’est pas parti.' } : { envoyes });
  } catch (e) {
    console.error(e);
    return reply({ error: 'Notification impossible.' });
  }
});
