// Base URL of the Flask backend. Set VITE_API_URL in .env when the backend
// runs somewhere other than your own computer.
export const API_URL = (import.meta.env.VITE_API_URL || "http://127.0.0.1:5000").replace(/\/$/, "");
