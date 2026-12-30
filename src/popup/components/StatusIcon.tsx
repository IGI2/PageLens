const SHAPES = {
  check: 'M5 8.3l2 2 4-4.4',
  cross: 'M5.7 5.7l4.6 4.6M10.3 5.7l-4.6 4.6',
  question: 'M6.2 6.3a1.8 1.8 0 1 1 2.6 1.6c-.5.3-.8.6-.8 1.1M8 11.2v.1',
} as const

/** A filled circle in the text's colour with the shape cut out of it. */
export function StatusIcon({ shape }: { shape: keyof typeof SHAPES }) {
  return (
    <svg
      viewBox="0 0 16 16"
      width={16}
      height={16}
      aria-hidden
      className="shrink-0"
    >
      <circle cx={8} cy={8} r={8} fill="currentColor" />
      <path
        d={SHAPES[shape]}
        fill="none"
        strokeWidth={1.6}
        strokeLinecap="round"
        strokeLinejoin="round"
        className="stroke-ij-bg"
      />
    </svg>
  )
}
