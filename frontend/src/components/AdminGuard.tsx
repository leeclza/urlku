import { useState, type FormEvent, type ReactNode } from "react";
import { useQuery } from "@tanstack/react-query";
import { api, errorMessage } from "../services/api";
import { setAdminToken } from "../lib/adminSession";
import { useAdmin } from "../hooks/useAdmin";
import { SpinnerIcon } from "./Icons";

function LoginForm() {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);

  async function onSubmit(e: FormEvent) {
    e.preventDefault();
    setPending(true);
    setError(null);
    try {
      const res = await api.adminLogin(username, password);
      setAdminToken(res.token);
    } catch (err) {
      setError(errorMessage(err));
    } finally {
      setPending(false);
    }
  }

  return (
    <div className="mx-auto max-w-sm px-4 pb-16 pt-12 sm:pt-20">
      <form onSubmit={onSubmit} className="card space-y-4 p-6">
        <div>
          <h1 className="text-2xl font-extrabold tracking-tight">Login admin</h1>
          <p className="mt-1 text-sm text-slate-500 dark:text-slate-400">Dashboard hanya untuk admin.</p>
        </div>
        <label className="block space-y-1.5">
          <span className="text-sm font-semibold">Username</span>
          <input className="input" autoComplete="username" value={username} onChange={(e) => setUsername(e.target.value)} required />
        </label>
        <label className="block space-y-1.5">
          <span className="text-sm font-semibold">Password</span>
          <input
            className="input"
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
          />
        </label>
        {error && (
          <p role="alert" className="text-sm text-red-600 dark:text-red-400">
            {error}
          </p>
        )}
        <button type="submit" className="btn-primary w-full" disabled={pending}>
          {pending ? <SpinnerIcon /> : null} Masuk
        </button>
      </form>
    </div>
  );
}

/** Renders children only for a logged-in admin (token verified by the backend). */
export function AdminGuard({ children }: { children: ReactNode }) {
  const { token } = useAdmin();
  const check = useQuery({
    queryKey: ["admin-me", token],
    queryFn: async () => {
      try {
        await api.adminMe(token!);
        return true;
      } catch {
        setAdminToken(null); // expired or invalid
        return false;
      }
    },
    enabled: token !== null,
    retry: false,
    staleTime: 60_000,
  });

  if (!token || check.data === false) return <LoginForm />;
  if (check.isPending)
    return (
      <div className="flex items-center justify-center gap-2 py-20 text-sm text-slate-500">
        <SpinnerIcon /> Memeriksa sesi...
      </div>
    );
  return <>{children}</>;
}
