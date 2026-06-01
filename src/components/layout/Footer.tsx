import { Lightbulb, Twitter, Linkedin, Instagram } from "lucide-react";
import { Link } from "react-router-dom";

export function Footer() {
  return (
    <footer className="border-t border-white/6 bg-glass-frosted">
      <div className="container py-12">
        <div className="grid grid-cols-1 gap-8 md:grid-cols-4">
          <div>
            <div className="flex items-center gap-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl gradient-primary text-primary-foreground shadow-glow">
                <Lightbulb className="h-5 w-5" />
              </div>
              <div>
                <div className="font-semibold gradient-text">StartupDesk</div>
                <p className="text-sm text-muted-foreground mt-1">
                  AI business planning & growth for ultimate startups
                </p>
              </div>
            </div>
          </div>

          <div>
            <h4 className="mb-4 font-semibold">Product</h4>
            <ul className="flex flex-col gap-3 text-sm text-muted-foreground">
              <li>
                <Link to="/plan" className="hover:text-primary transition-colors">Business Plans</Link>
              </li>
              <li>
                <Link to="/ai-agent" className="hover:text-primary transition-colors">AI Advisor</Link>
              </li>
              <li>
                <Link to="/insights" className="hover:text-primary transition-colors">Market Research</Link>
              </li>
            </ul>
          </div>

          <div>
            <h4 className="mb-4 font-semibold">Company</h4>
            <ul className="flex flex-col gap-3 text-sm text-muted-foreground">
              <li>
                <Link to="/about" className="hover:text-primary transition-colors">About</Link>
              </li>
              <li>
                <Link to="/careers" className="hover:text-primary transition-colors">Careers</Link>
              </li>
              <li>
                <Link to="/contact" className="hover:text-primary transition-colors">Contact</Link>
              </li>
            </ul>
          </div>

          <div>
            <h4 className="mb-3 font-semibold">Follow Us</h4>
            <div className="flex items-center gap-3">
              <button className="p-2 rounded-md bg-background/20 hover:bg-background/30 hover:text-primary transition-colors">
                <Twitter className="h-4 w-4" />
              </button>
              <button className="p-2 rounded-md bg-background/20 hover:bg-background/30 hover:text-primary transition-colors">
                <Linkedin className="h-4 w-4" />
              </button>
              <button className="p-2 rounded-md bg-background/20 hover:bg-background/30 hover:text-primary transition-colors">
                <Instagram className="h-4 w-4" />
              </button>
            </div>
            <p className="mt-4 text-sm text-muted-foreground">
              © {new Date().getFullYear()} StartupDesk. All rights reserved.
            </p>
          </div>
        </div>
      </div>
    </footer>
  );
}
