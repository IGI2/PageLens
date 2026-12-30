import { useEffect, useRef, type FocusEvent } from 'react'
import { formatGrams } from '@/lib/format'

/** How far the arrow keys move the monthly visits. */
export const VISITS_STEP = 1000

/**
 * The visits after one arrow-key press: a thousand up or down, never below 1.
 *
 * Done here rather than with the input's `step`: the browser counts a value as
 * valid only at min + n × step, so `step={1000}` with `min={1}` made 10,000
 * itself invalid, and screen readers announced the field as such.
 */
export function stepVisits(visits: number, direction: 1 | -1): number {
  return Math.max(1, visits + direction * VISITS_STEP)
}

/**
 * Safari on a Mac moves the cursor to the popup's first text field by itself and
 * selects what is in it, so the next key press would replace the number. This
 * gives that first focus back, unless the user clicked or pressed a key first.
 */
function useNoFocusOnOpen() {
  const allowed = useRef(false)
  useEffect(() => {
    const allow = () => {
      allowed.current = true
    }
    const events = ['pointerdown', 'keydown'] as const
    events.forEach((event) => addEventListener(event, allow, true))
    return () =>
      events.forEach((event) => removeEventListener(event, allow, true))
  }, [])
  return (e: FocusEvent<HTMLInputElement>) => {
    if (!allowed.current) e.target.blur()
    allowed.current = true
  }
}

interface Props {
  gramsPerView: number
  monthlyVisits: number
  onVisitsChange: (visits: number) => void
}

export function CarbonEstimateCard({
  gramsPerView,
  monthlyVisits,
  onVisitsChange,
}: Props) {
  const gramsPerYear = gramsPerView * monthlyVisits * 12
  const handleFocus = useNoFocusOnOpen()

  return (
    <section className="flex flex-col gap-2">
      <div className="flex items-stretch gap-3">
        <div className="flex flex-1 flex-col rounded-ij-md border border-ij-border safari:border-transparent safari:bg-ij-card p-3">
          <span className="text-xl font-semibold tabular-nums">
            {formatGrams(gramsPerView)}
          </span>
          <span className="text-xs text-ij-text-secondary">CO₂ per view</span>
        </div>
        <div className="flex flex-1 flex-col rounded-ij-md border border-ij-border safari:border-transparent safari:bg-ij-card p-3">
          <span className="text-xl font-semibold tabular-nums">
            {formatGrams(gramsPerYear)}
          </span>
          <span className="text-xs text-ij-text-secondary">CO₂ per year</span>
        </div>
      </div>

      <label className="flex items-center justify-between gap-2 text-xs text-ij-text-secondary">
        <span>Monthly visits</span>
        <input
          type="number"
          min={1}
          step={1}
          value={monthlyVisits}
          onFocus={handleFocus}
          onChange={(e) => {
            const next = Number(e.target.value)
            if (Number.isFinite(next) && next >= 1)
              onVisitsChange(Math.round(next))
          }}
          onKeyDown={(e) => {
            if (e.key !== 'ArrowUp' && e.key !== 'ArrowDown') return
            e.preventDefault()
            onVisitsChange(
              stepVisits(monthlyVisits, e.key === 'ArrowUp' ? 1 : -1),
            )
          }}
          // The spin buttons would step by 1; the arrow keys step by a
          // thousand, so the buttons are hidden rather than inconsistent.
          className="w-28 rounded-ij-sm border border-ij-border bg-transparent safari:bg-ij-card px-2 py-1 text-right tabular-nums text-ij-text [appearance:textfield] focus:border-ij-primary focus:outline-none [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:appearance-none"
        />
      </label>
    </section>
  )
}
