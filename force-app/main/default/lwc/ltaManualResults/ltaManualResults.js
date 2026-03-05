import { LightningElement, api } from 'lwc';

export default class LtaManualResults extends LightningElement {
  @api manual;

  get hasIds() {
    return this.manual?.extractedIds && this.manual.extractedIds.length > 0;
  }

  get hasRecs() {
    return this.manual?.recommendations && this.manual.recommendations.length > 0;
  }

  get pairs() {
    const m = this.manual?.objectCounts || {};
    return Object.keys(m).sort((a, b) => (m[b] || 0) - (m[a] || 0)).map((k) => ({ key: k, value: m[k] }));
  }
}
