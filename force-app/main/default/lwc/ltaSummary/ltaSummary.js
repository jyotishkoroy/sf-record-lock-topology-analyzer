import { LightningElement, api } from 'lwc';

export default class LtaSummary extends LightningElement {
  @api summary;
  @api startTime;
  @api endTime;

  get windowText() {
    if (!this.startTime || !this.endTime) return '—';
    try {
      return `${new Date(this.startTime).toLocaleString()} → ${new Date(this.endTime).toLocaleString()}`;
    } catch {
      return '—';
    }
  }

  get hasRecommendations() {
    return this.summary?.recommendations && this.summary.recommendations.length > 0;
  }

  get hasHotspots() {
    return this.summary?.objectHotspots && Object.keys(this.summary.objectHotspots).length > 0;
  }

  get hotspotPairs() {
    const m = this.summary?.objectHotspots || {};
    return Object.keys(m)
      .sort((a, b) => (m[b] || 0) - (m[a] || 0))
      .slice(0, 12)
      .map((k) => ({ key: k, value: m[k] }));
  }
}
