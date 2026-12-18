import { toast } from "sonner";

// Base URL of the Flask backend. Set VITE_API_URL in .env when the backend
// runs somewhere other than your own computer.
export const API_URL = (import.meta.env.VITE_API_URL || "http://127.0.0.1:5000").replace(/\/$/, "");

// The live backend runs on a free host that goes to sleep after 15 minutes
// without visitors. While it wakes up (up to about a minute), requests fail
// straight away with "Failed to fetch" or a 502/503. Instead of showing an
// error, we wait and try again until the server is back.
const WAKE_TIMEOUT_MS = 90_000;
const RETRY_DELAYS_MS = [2_000, 4_000, 6_000, 8_000, 10_000];

const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms));

function isBackendUrl(input: RequestInfo | URL): boolean {
  const url = typeof input === "string" ? input : input instanceof URL ? input.href : input.url;
  return url.startsWith(API_URL);
}

function isWakingUp(response: Response): boolean {
  return response.status === 502 || response.status === 503 || response.status === 504;
}

export function installBackendWakeUp(): void {
  if (typeof window === "undefined" || (window as { __wakeUpInstalled?: boolean }).__wakeUpInstalled) return;
  (window as { __wakeUpInstalled?: boolean }).__wakeUpInstalled = true;

  const originalFetch = window.fetch.bind(window);

  window.fetch = async (input: RequestInfo | URL, init?: RequestInit) => {
    if (!isBackendUrl(input)) return originalFetch(input, init);

    const started = Date.now();
    let attempt = 0;
    let toastId: string | number | undefined;

    for (;;) {
      try {
        // A Request body can only be read once, so retries reuse a fresh copy.
        const request = input instanceof Request ? input.clone() : input;
        const response = await originalFetch(request, init);
        if (!isWakingUp(response) || Date.now() - started > WAKE_TIMEOUT_MS) {
          if (toastId !== undefined) toast.dismiss(toastId);
          return response;
        }
      } catch (error) {
        // Network errors are retried; anything after the time limit is passed on.
        if (Date.now() - started > WAKE_TIMEOUT_MS || init?.signal?.aborted) {
          if (toastId !== undefined) toast.dismiss(toastId);
          throw error;
        }
      }

      if (toastId === undefined) {
        toastId = toast.loading("Waking up the AI server… this can take up to a minute on the free plan.");
      }
      await sleep(RETRY_DELAYS_MS[Math.min(attempt, RETRY_DELAYS_MS.length - 1)]);
      attempt += 1;
    }
  };

  // Start waking the server as soon as the site opens, so it is usually
  // ready by the time someone asks the AI something.
  originalFetch(`${API_URL}/api/health`).catch(() => undefined);
}
