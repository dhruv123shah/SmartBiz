import { Header } from "@/components/layout/Header";
import { Footer } from "@/components/layout/Footer";
import { Mail, MessageSquare, MapPin, Send } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";

const CONTACT_EMAIL = "shahdhruv47048@gmail.com";

export default function ContactPage() {
  // There is no mail server behind this demo, so the form opens the
  // visitor's own email app with the message already filled in.
  const handleSubmit = (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    const form = new FormData(e.currentTarget);
    const name = `${form.get("firstName") ?? ""} ${form.get("lastName") ?? ""}`.trim();
    const subject = String(form.get("subject") || "SmartBiz question");
    const body = `${form.get("message") ?? ""}\n\n— ${name || "A SmartBiz user"} (${form.get("email") ?? ""})`;
    window.location.href = `mailto:${CONTACT_EMAIL}?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`;
  };

  return (
    <div className="min-h-screen flex flex-col pt-16">
      <Header />
      <main className="flex-1 bg-muted/20 pb-20">
        
        {/* Header */}
        <section className="py-16 text-center px-4 max-w-3xl mx-auto">
          <h1 className="text-4xl md:text-5xl font-bold mb-6">Get in Touch</h1>
          <p className="text-xl text-muted-foreground">
            Have a question, found a bug, or want to share feedback? Reach out below.
          </p>
        </section>

        {/* Content */}
        <div className="container max-w-6xl mx-auto px-4 grid grid-cols-1 lg:grid-cols-3 gap-8">
          
          {/* Contact Info (Left Column) */}
          <div className="space-y-6">
            <Card>
              <CardContent className="flex items-start gap-4 p-6">
                <div className="bg-primary/10 p-3 rounded-xl shrink-0">
                  <MessageSquare className="w-6 h-6 text-primary" />
                </div>
                <div>
                  <h3 className="font-semibold text-lg mb-1">Report a Bug</h3>
                  <p className="text-sm text-muted-foreground mb-3">Found something broken? Let me know.</p>
                  <a href="https://github.com/dhruv123shah/SmartBiz/issues" className="text-sm font-medium text-primary hover:underline">Open a GitHub issue</a>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-start gap-4 p-6">
                <div className="bg-primary/10 p-3 rounded-xl shrink-0">
                  <Mail className="w-6 h-6 text-primary" />
                </div>
                <div>
                  <h3 className="font-semibold text-lg mb-1">Partnerships</h3>
                  <p className="text-sm text-muted-foreground mb-3">Want to collaborate or chat about the project?</p>
                  <a href="https://github.com/dhruv123shah" className="text-sm font-medium text-primary hover:underline">github.com/dhruv123shah</a>
                </div>
              </CardContent>
            </Card>

            <Card>
              <CardContent className="flex items-start gap-4 p-6">
                <div className="bg-primary/10 p-3 rounded-xl shrink-0">
                  <MapPin className="w-6 h-6 text-primary" />
                </div>
                <div>
                  <h3 className="font-semibold text-lg mb-1">Based In</h3>
                  <p className="text-sm text-muted-foreground">
                    Winnipeg, Manitoba, Canada
                  </p>
                </div>
              </CardContent>
            </Card>
          </div>

          {/* Contact Form (Main Column) */}
          <Card className="lg:col-span-2 shadow-lg border-primary/10">
            <CardHeader>
              <CardTitle>Send us a message</CardTitle>
              <CardDescription>Fill out the form and your email app will open with the message ready to send.</CardDescription>
            </CardHeader>
            <CardContent>
              <form className="space-y-6" onSubmit={handleSubmit}>
                <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
                  <div className="space-y-2">
                    <Label htmlFor="first-name">First name</Label>
                    <Input id="first-name" name="firstName" placeholder="John" />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="last-name">Last name</Label>
                    <Input id="last-name" name="lastName" placeholder="Doe" />
                  </div>
                </div>
                
                <div className="space-y-2">
                  <Label htmlFor="email">Email address</Label>
                  <Input id="email" name="email" type="email" placeholder="john@company.com" required />
                </div>

                <div className="space-y-2">
                  <Label htmlFor="subject">Subject</Label>
                  <Input id="subject" name="subject" placeholder="How can we help?" />
                </div>
                
                <div className="space-y-2">
                  <Label htmlFor="message">Message</Label>
                  <Textarea 
                    id="message"
                    name="message"
                    required
                    placeholder="Tell us a little bit about your project or issue..." 
                    className="min-h-[150px] resize-none" 
                  />
                </div>
                
                <Button type="submit" className="w-full sm:w-auto" size="lg">
                  <Send className="w-4 h-4 mr-2" /> Send Message
                </Button>
              </form>
            </CardContent>
          </Card>
        </div>
      </main>
      <Footer />
    </div>
  );
}
