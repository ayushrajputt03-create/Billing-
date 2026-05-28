import Link from 'next/link';

const panels = [
  { title: 'Super Admin', href: '/dashboard/super-admin', desc: 'Manage schools, pricing, billing and subscriptions.' },
  { title: 'Principal', href: '/dashboard/principal', desc: 'Manage students, teachers, classes, fees and reports.' },
  { title: 'Teacher', href: '/dashboard/teacher', desc: 'Mark attendance, manage homework and submit marks.' },
  { title: 'Student', href: '/dashboard/student', desc: 'Track attendance, homework, results and fee status.' },
  { title: 'Parent', href: '/dashboard/parent', desc: 'Monitor child profile, attendance, notices and fees.' }
];

export default function DashboardPage() {
  return (
    <main className="mx-auto min-h-screen max-w-6xl p-6">
      <h1 className="mb-2 text-3xl font-bold text-brand-600">School ERP SaaS MVP</h1>
      <p className="mb-6 text-slate-600">Choose a role panel to preview role-based experiences.</p>
      <div className="grid gap-4 md:grid-cols-2">
        {panels.map((panel) => (
          <Link key={panel.href} href={panel.href} className="rounded-xl border bg-white p-5 shadow-sm hover:border-brand-500">
            <h2 className="font-semibold text-slate-900">{panel.title} Panel</h2>
            <p className="mt-1 text-sm text-slate-600">{panel.desc}</p>
          </Link>
        ))}
      </div>
    </main>
  );
}
