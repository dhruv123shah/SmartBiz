import { createRoot } from "react-dom/client";
import App from "./App.tsx";
import "./index.css";
import { installBackendWakeUp } from "./lib/api";

// Retry backend calls while the free server wakes up (see lib/api.ts).
installBackendWakeUp();

createRoot(document.getElementById("root")!).render(<App />);
