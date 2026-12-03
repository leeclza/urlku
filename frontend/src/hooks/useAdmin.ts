import { useEffect, useState } from "react";
import { ADMIN_CHANGED_EVENT, getAdminToken, setAdminToken } from "../lib/adminSession";

/** Reactive admin token + logout helper. */
export function useAdmin() {
  const [token, setToken] = useState<string | null>(getAdminToken);

  useEffect(() => {
    const refresh = () => setToken(getAdminToken());
    window.addEventListener(ADMIN_CHANGED_EVENT, refresh);
    return () => window.removeEventListener(ADMIN_CHANGED_EVENT, refresh);
  }, []);

  return { token, isAdmin: token !== null, logout: () => setAdminToken(null) };
}
