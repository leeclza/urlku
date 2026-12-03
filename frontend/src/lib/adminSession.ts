/** Admin session token (issued by the backend after login). */
const KEY = "urlku:admin-token";
const EVENT = "urlku:admin-changed";

export function getAdminToken(): string | null {
  try {
    return sessionStorage.getItem(KEY);
  } catch {
    return null;
  }
}

export function setAdminToken(token: string | null): void {
  try {
    if (token) sessionStorage.setItem(KEY, token);
    else sessionStorage.removeItem(KEY);
  } catch {
    /* storage unavailable */
  }
  window.dispatchEvent(new Event(EVENT));
}

export const ADMIN_CHANGED_EVENT = EVENT;
