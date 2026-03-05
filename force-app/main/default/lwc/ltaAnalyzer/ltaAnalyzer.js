import { LightningElement, track } from 'lwc';
import analyzeAsyncJobs from '@salesforce/apex/LtaController.analyzeAsyncJobs';
import analyzeManual from '@salesforce/apex/LtaController.analyzeManual';

export default class LtaAnalyzer extends LightningElement {
  lookbackDays = 7;
  maxJobs = 500;

  @track analysis;
  @track manual;
  @track busy = false;
  @track error;
  @track manualError;
  manualText = '';

  handleLookbackChange(event) {
    const v = parseInt(event.target.value, 10);
    if (!Number.isNaN(v)) this.lookbackDays = v;
  }

  handleMaxJobsChange(event) {
    const v = parseInt(event.target.value, 10);
    if (!Number.isNaN(v)) this.maxJobs = v;
  }

  async runAnalysis() {
    this.error = null;
    this.analysis = null;
    this.busy = true;
    try {
      this.analysis = await analyzeAsyncJobs({ lookbackDays: this.lookbackDays, maxJobs: this.maxJobs });
    } catch (e) {
      this.error = this.normalizeError(e);
    } finally {
      this.busy = false;
    }
  }

  reset() {
    this.error = null;
    this.analysis = null;
    this.lookbackDays = 7;
    this.maxJobs = 500;
  }

  handleManualText(event) {
    this.manualText = event.target.value;
  }

  async runManual() {
    this.manualError = null;
    this.manual = null;
    this.busy = true;
    try {
      this.manual = await analyzeManual({ pastedText: this.manualText });
    } catch (e) {
      this.manualError = this.normalizeError(e);
    } finally {
      this.busy = false;
    }
  }

  clearManual() {
    this.manualText = '';
    this.manual = null;
    this.manualError = null;
  }

  normalizeError(e) {
    if (!e) return 'Unknown error';
    if (Array.isArray(e.body)) return e.body.map((x) => x.message).join('; ');
    if (typeof e.body?.message === 'string') return e.body.message;
    if (typeof e.message === 'string') return e.message;
    return JSON.stringify(e);
  }
}
