import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer, Cell } from 'recharts';
import { priorityColors, priorityLabels } from '../../utils/categoryColors';

export default function PriorityBarChart({ reminders }) {
  const data = Object.entries(priorityColors).map(([key, color]) => ({
    name: priorityLabels[key],
    value: reminders.filter((r) => r.priority === key).length,
    color: color.hex,
  }));

  return (
    <ResponsiveContainer width="100%" height={180}>
      <BarChart data={data} barSize={32}>
        <XAxis dataKey="name" tick={{ fontSize: 12, fill: '#9ca3af' }} axisLine={false} tickLine={false} />
        <YAxis tick={{ fontSize: 12, fill: '#9ca3af' }} axisLine={false} tickLine={false} allowDecimals={false} />
        <Tooltip
          contentStyle={{ background: '#1f2937', border: 'none', borderRadius: 12, fontSize: 12 }}
          itemStyle={{ color: '#e5e7eb' }}
          cursor={{ fill: 'rgba(255,255,255,0.05)' }}
        />
        <Bar dataKey="value" radius={[6, 6, 0, 0]}>
          {data.map((entry, i) => (
            <Cell key={i} fill={entry.color} />
          ))}
        </Bar>
      </BarChart>
    </ResponsiveContainer>
  );
}
