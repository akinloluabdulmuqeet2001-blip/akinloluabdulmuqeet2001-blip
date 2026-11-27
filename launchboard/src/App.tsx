import { useMemo, useState } from "react";

type Status = "Planned" | "In progress" | "Done";
type Project = { id: number; name: string; owner: string; status: Status; due: string; description: string };
const seed: Project[] = [
  { id: 1, name: "Customer portal", owner: "Product", status: "In progress", due: "2026-12-05", description: "Self-service account and support experience." },
  { id: 2, name: "Mobile onboarding", owner: "Mobile", status: "Planned", due: "2026-12-12", description: "A simpler first-run experience for new users." },
  { id: 3, name: "Analytics dashboard", owner: "Engineering", status: "Done", due: "2026-11-20", description: "Usage metrics and product health overview." }
];

export default function App() {
  const [projects, setProjects] = useState<Project[]>(() => {
    try { const saved = localStorage.getItem("launchboard-projects"); return saved ? JSON.parse(saved) as Project[] : seed; }
    catch { return seed; }
  });
  const [filter, setFilter] = useState<"All" | Status>("All");
  const [query, setQuery] = useState("");
  const [name, setName] = useState("");
  const [description, setDescription] = useState("");

  const visible = useMemo(() => projects.filter(p =>
    (filter === "All" || p.status === filter) &&
    (p.name + " " + p.description + " " + p.owner).toLowerCase().includes(query.toLowerCase())
  ), [projects, filter, query]);

  function save(next: Project[]) { setProjects(next); localStorage.setItem("launchboard-projects", JSON.stringify(next)); }
  function addProject(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!name.trim()) return;
    save([{ id: Date.now(), name: name.trim(), owner: "New project", status: "Planned", due: new Date().toISOString().slice(0, 10), description: description.trim() || "Add a project description." }, ...projects]);
    setName(""); setDescription("");
  }
  function changeStatus(id: number, status: Status) { save(projects.map(p => p.id === id ? { ...p, status } : p)); }
  function remove(id: number) { save(projects.filter(p => p.id !== id)); }

  const completed = projects.filter(p => p.status === "Done").length;
  return <main className="shell">
    <header className="top"><div><span className="eyebrow">PRODUCT OPERATIONS / DEMO</span><h1>LaunchBoard</h1><p>Plan the work. See the progress. Keep the team moving.</p></div><span className="avatar">AA</span></header>
    <section className="metrics">
      <article><small>Total projects</small><strong>{projects.length}</strong></article>
      <article><small>In progress</small><strong>{projects.filter(p => p.status === "In progress").length}</strong></article>
      <article><small>Completed</small><strong>{completed}</strong></article>
      <article><small>Completion rate</small><strong>{projects.length ? Math.round(completed / projects.length * 100) : 0}%</strong></article>
    </section>
    <section className="panel"><div className="section-heading"><div><span className="eyebrow">WORKSPACE</span><h2>Project overview</h2></div><input aria-label="Search projects" placeholder="Search projects..." value={query} onChange={e => setQuery(e.target.value)} /></div>
      <nav className="filters" aria-label="Filter projects">{(["All", "Planned", "In progress", "Done"] as const).map(f => <button key={f} className={filter === f ? "selected" : ""} onClick={() => setFilter(f)}>{f}</button>)}</nav>
      <div className="project-list">{visible.map(p => <article className="project" key={p.id}><div className="project-copy"><span className="eyebrow">{p.owner} · DUE {p.due}</span><h3>{p.name}</h3><p>{p.description}</p></div><div className="actions"><select aria-label={`Status for ${p.name}`} value={p.status} onChange={e => changeStatus(p.id, e.target.value as Status)}><option>Planned</option><option>In progress</option><option>Done</option></select><button className="delete" onClick={() => remove(p.id)} aria-label={`Delete ${p.name}`}>Delete</button></div></article>)}
      {visible.length === 0 && <p className="empty">No projects match. Try another search or filter.</p>}</div>
    </section>
    <section className="panel"><span className="eyebrow">ADD TO THE ROADMAP</span><h2>Create a project</h2><form onSubmit={addProject}><label>Project name<input required value={name} onChange={e => setName(e.target.value)} placeholder="e.g. Billing redesign" /></label><label>Description<input value={description} onChange={e => setDescription(e.target.value)} placeholder="What outcome should this project deliver?" /></label><button className="primary">Add project</button></form></section>
    <footer>LaunchBoard is a portfolio demo by Akinlolu Abdulmuqeet. Sample data is stored in this browser only.</footer>
  </main>;
}