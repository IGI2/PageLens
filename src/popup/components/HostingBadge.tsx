import type { HostingResult } from '@/core/types'
import { StatusIcon } from './StatusIcon'

const CONFIG = {
  green: { icon: 'check', label: 'Green hosted', className: 'text-ij-success' },
  unknown: {
    icon: 'question',
    label: 'Hosting unknown',
    className: 'text-ij-text-tertiary',
  },
  'not-green': {
    icon: 'cross',
    label: 'Not green hosted',
    className: 'text-ij-error',
  },
} as const

export function HostingBadge({ hosting }: { hosting: HostingResult }) {
  const { icon, label, className } = CONFIG[hosting.status]
  return (
    <div className="flex items-center gap-2 text-sm">
      <span className={`flex items-center gap-2 font-medium ${className}`}>
        <StatusIcon shape={icon} />
        {label}
      </span>
      {hosting.hostedBy && (
        <span
          className="truncate text-xs text-ij-text-tertiary"
          title={hosting.hostedBy}
        >
          · {hosting.hostedBy}
        </span>
      )}
    </div>
  )
}
