// Campus matching (docs/proposal.md §8):
//   match = Σ(weight_c × avg_c) / Σ(weight_c), over the categories you weighted.
// Coverage = share of the user's total weight that the campus has ratings for, so a
// campus rated in only one category you care about doesn't outrank well-rated ones.
// avg_c is shrunk toward that category's site-wide mean by its rating count
// (same Bayesian idea as ranked_score), so one glowing review can't top the list.
const PRIOR_WEIGHT = 3

export function computeMatches(locations, categoryScores, weights, { minCoverage = 0.5 } = {}) {
  const totalWeight = Object.values(weights).reduce((a, w) => a + w, 0)
  if (totalWeight === 0) return []

  const totals = new Map() // category -> { sum, count } across all campuses
  for (const s of categoryScores) {
    const t = totals.get(s.category) ?? { sum: 0, count: 0 }
    t.sum += Number(s.avg_stars) * Number(s.rating_count)
    t.count += Number(s.rating_count)
    totals.set(s.category, t)
  }

  const byLocation = new Map()
  for (const s of categoryScores) {
    if (!byLocation.has(s.location_id)) byLocation.set(s.location_id, new Map())
    const n = Number(s.rating_count)
    const raw = Number(s.avg_stars)
    const { sum, count } = totals.get(s.category)
    const adjusted = (PRIOR_WEIGHT * (sum / count) + n * raw) / (PRIOR_WEIGHT + n)
    byLocation.get(s.location_id).set(s.category, { raw, adjusted })
  }

  const results = []
  for (const loc of locations) {
    const scores = byLocation.get(loc.id)
    if (!scores) continue
    let num = 0
    let den = 0
    let rated = 0
    const contributions = []
    for (const [cat, w] of Object.entries(weights)) {
      if (w <= 0 || !totals.has(cat)) continue
      // Unrated here = no evidence, so score it at the site-wide mean (the n = 0
      // case of the shrinkage above) instead of skipping a category you care about.
      const t = totals.get(cat)
      const { raw, adjusted } = scores.get(cat) ?? { raw: null, adjusted: t.sum / t.count }
      num += w * adjusted
      den += w
      if (raw === null) continue
      rated += w
      contributions.push({ category: cat, weight: w, avg: raw })
    }
    if (rated === 0) continue
    const coverage = rated / totalWeight
    if (coverage < minCoverage) continue
    // "Why": categories you weighted highest where this campus scores well (≥ 4).
    const why = contributions
      .filter((c) => c.avg >= 4)
      .sort((a, b) => b.weight - a.weight || b.avg - a.avg)
      .slice(0, 3)
    results.push({ location: loc, score: num / den, coverage, why })
  }
  return results.sort((a, b) => b.score - a.score || b.coverage - a.coverage)
}
