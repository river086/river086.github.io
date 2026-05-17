// Lightweight SVG sparkline — no external dependency.
// Given a numeric series, renders a smooth line + filled area.
// Empty / single-point series renders a flat baseline so the
// component never disappears (consistent layout slot).

interface Props {
  data: number[];
  width?: number;
  height?: number;
}

export function Sparkline(props: Props) {
  const w = () => props.width ?? 300;
  const h = () => props.height ?? 80;
  const padding = 4;

  const points = () => {
    const data = props.data;
    if (data.length === 0) return '';
    if (data.length === 1) {
      const y = h() / 2;
      return `${padding},${y} ${w() - padding},${y}`;
    }
    const min = Math.min(...data);
    const max = Math.max(...data);
    const range = max - min || 1;
    const innerW = w() - padding * 2;
    const innerH = h() - padding * 2;
    return data
      .map((v, i) => {
        const x = padding + (i / (data.length - 1)) * innerW;
        const y = padding + innerH - ((v - min) / range) * innerH;
        return `${x.toFixed(1)},${y.toFixed(1)}`;
      })
      .join(' ');
  };

  const areaPath = () => {
    const pts = points();
    if (!pts) return '';
    return `M ${pts.replace(/ /g, ' L ')} L ${w() - padding},${h() - padding} L ${padding},${h() - padding} Z`;
  };

  return (
    <svg class="sparkline" viewBox={`0 0 ${w()} ${h()}`} preserveAspectRatio="none">
      <defs>
        <linearGradient id="sparklineGrad" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="#667eea" stop-opacity="0.6" />
          <stop offset="100%" stop-color="#667eea" stop-opacity="0" />
        </linearGradient>
      </defs>
      <path class="area" d={areaPath()} />
      <polyline class="line" points={points()} />
    </svg>
  );
}
