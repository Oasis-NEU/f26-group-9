import { supabase } from '../lib/supabase'
import { unwrap } from './unwrap'

export function isNuEmail(email) {
  return /^[^\s@]+@northeastern\.edu$/i.test(email.trim())
}

// Supabase's default email template (used until custom SMTP is set up) sends a
// sign-in link, not a code, so point the link back at /login, which forwards
// to `next` once supabase-js picks the session out of the URL.
export async function requestCode(email, next = '/') {
  const emailRedirectTo = `${window.location.origin}/login?next=${encodeURIComponent(next)}`
  unwrap(
    await supabase.auth.signInWithOtp({ email: email.trim(), options: { shouldCreateUser: true, emailRedirectTo } }),
  )
}

export async function verifyCode(email, token) {
  return unwrap(await supabase.auth.verifyOtp({ email: email.trim(), token: token.trim(), type: 'email' }))
}

export async function signOut() {
  unwrap(await supabase.auth.signOut())
}

export async function getProfile(userId) {
  return unwrap(await supabase.from('profiles').select('id, email, is_admin').eq('id', userId).maybeSingle())
}
