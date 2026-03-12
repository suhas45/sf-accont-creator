import { LightningElement, track } from 'lwc';
import createAccount from '@salesforce/apex/AccountService.createAccount';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AccountCreator extends LightningElement {
    @track form = {
        Name: '',
        Phone: '',
        Website: '',
        Industry: '',
        Type: '',
        AnnualRevenue: null,
        BillingStreet: '',
        BillingCity: '',
        BillingState: '',
        BillingPostalCode: '',
        BillingCountry: ''
    };

    @track isSubmitting = false;

    get typeOptions() {
        return [
            { label: 'Prospect', value: 'Prospect' },
            { label: 'Customer', value: 'Customer' },
            { label: 'Partner', value: 'Partner' }
        ];
    }

    get industryOptions() {
        return [
            { label: 'Technology', value: 'Technology' },
            { label: 'Finance', value: 'Finance' },
            { label: 'Other', value: 'Other' }
        ];
    }

    handleChange(event) {
        const field = event.target.name;
        let value = event.target.value;
        if (field === 'AnnualRevenue' && value !== null && value !== '') {
            // Normalize numeric input
            value = value.replace(/,/g, '');
        }
        this.form = { ...this.form, [field]: value };
    }

    validate() {
        const errors = [];
        if (!this.form.Name || this.form.Name.trim() === '') {
            errors.push('Account Name is required');
        }
        if (this.form.AnnualRevenue && isNaN(this.form.AnnualRevenue)) {
            errors.push('Annual Revenue must be numeric');
        }
        return errors;
    }

    handleSubmit() {
        const errors = this.validate();
        if (errors.length > 0) {
            this.showToast('Validation Error', errors.join('; '), 'error');
            return;
        }

        this.isSubmitting = true;
        // Create shallow copy to pass to Apex
        const payload = { ...this.form };
        // Convert empty strings to null where appropriate (optional)
        Object.keys(payload).forEach(key => {
            if (payload[key] === '') payload[key] = null;
        });

        createAccount({ accountData: payload })
            .then(result => {
                if (result && result.success) {
                    this.showToast('Success', 'Account created successfully', 'success');
                    // Optionally clear form
                    this.resetForm();
                    // Dispatch custom event to notify parent pages if needed
                    this.dispatchEvent(new CustomEvent('accountcreated', { detail: result.accountId }));
                } else {
                    const errs = (result && result.errors) ? result.errors.join('; ') : 'Unknown error';
                    this.showToast('Error', errs, 'error');
                }
            })
            .catch(error => {
                const message = (error && error.body && error.body.message) ? error.body.message : JSON.stringify(error);
                this.showToast('Error', message, 'error');
            })
            .finally(() => {
                this.isSubmitting = false;
            });
    }

    resetForm() {
        this.form = {
            Name: '',
            Phone: '',
            Website: '',
            Industry: '',
            Type: '',
            AnnualRevenue: null,
            BillingStreet: '',
            BillingCity: '',
            BillingState: '',
            BillingPostalCode: '',
            BillingCountry: ''
        };
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}