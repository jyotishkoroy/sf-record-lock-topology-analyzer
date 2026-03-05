import { LightningElement, api } from 'lwc';

const COLS = [
  { label: 'Created', fieldName: 'created', type: 'text', initialWidth: 170 },
  { label: 'Job type', fieldName: 'jobType', type: 'text', initialWidth: 120 },
  { label: 'Job Id', fieldName: 'jobIdShort', type: 'text', initialWidth: 120 },
  { label: 'Record', fieldName: 'recordLink', type: 'url', typeAttributes: { label: { fieldName: 'recordLabel' }, target: '_blank' } },
  { label: 'Signature', fieldName: 'signature', type: 'text', wrapText: true }
];

export default class LtaIncidentsTable extends LightningElement {
  @api incidents = [];
  columns = COLS;

  get rows() {
    const list = this.incidents || [];
    return list.map((i) => {
      const created = i.createdDate ? new Date(i.createdDate).toLocaleString() : '';
      const jobIdShort = i.jobId ? String(i.jobId).slice(0, 8) + '…' : '';
      const recordLabel = i.recordId ? (i.sObjectType ? `${i.sObjectType}` : 'Record') + ' ' + String(i.recordId).slice(0, 8) + '…' : '—';
      const recordLink = i.recordUrl ? i.recordUrl : null;
      return {
        rowKey: `${i.jobId}-${i.recordId || 'none'}-${created}`,
        created,
        jobType: i.jobType,
        jobIdShort,
        recordLabel,
        recordLink,
        signature: i.signature || ''
      };
    });
  }
}
