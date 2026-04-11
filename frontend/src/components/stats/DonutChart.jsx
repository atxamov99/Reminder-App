import { PieChart, Pie, Cell, Tooltip, ResponsiveContainer, Legend } from 'recharts';
import { categoryColors, categoryLabels } from '../../utils/categoryColors';

export default function DonutChart({ reminders }) {
  const data = Object.entries(categoryColors)
    .map(([key, color]) => ({
      name: categoryLabels[key],
      value: reminders.filter((r) => r.category === key).length,
      color: color.hex,
    }))
    .filter((d) => d.value > 0);

  if (!data.length) return (
    <div className="flex items-center justify-center h-40 text-sm text-gray-400">Ma'lumot yo'q</div>
  );

  return (
    <ResponsiveContainer width="100%" height={200}>
      <PieChart>
        <Pie data={data} cx="50%" cy="50%" innerRadius={55} outerRadius={80} paddingAngle={3} dataKey="value">
          {data.map((entry, i) => (
            <Cell key={i} fill={entry.color} />
          ))}
        </Pie>
        <Tooltip
          contentStyle={{ background: '#1f2937', border: 'none', borderRadius: 12, fontSize: 12 }}
          itemStyle={{ color: '#e5e7eb' }}
        />
        <Legend iconType="circle" iconSize={8} wrapperStyle={{ fontSize: 12 }} />
      </PieChart>
    </ResponsiveContainer>
  );
}
