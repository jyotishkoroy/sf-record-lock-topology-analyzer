import { LightningElement, api } from 'lwc';

export default class LtaInlineAlert extends LightningElement {
  @api variant = 'error';
  @api title = 'Notice';
  @api message = '';

  get containerClass() {
    const base = 'slds-notify slds-notify_alert slds-theme_alert-texture';
    if (this.variant === 'warning') return `${base} slds-theme_warning`;
    if (this.variant === 'success') return `${base} slds-theme_success`;
    return `${base} slds-theme_error`;
  }
}
