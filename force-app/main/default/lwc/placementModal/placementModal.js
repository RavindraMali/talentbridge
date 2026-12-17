import LightningModal from 'lightning/modal';
import { api, wire } from 'lwc';
import getOpenRequisitions from '@salesforce/apex/PlacementController.getOpenRequisitions';
import createPlacement from '@salesforce/apex/PlacementController.createPlacement';
export default class PlacementModal extends LightningModal {

    @api candidateId;
    @api candidateName;

    options = [];
    requisitionId;
    errorMessage;
    isSaving = false;

    get modalTitle() {
    return this.candidateName
        ? `Create Placement - ${this.candidateName}`
        : 'Create Placement';
    }

    @wire(getOpenRequisitions)
    wiredRequisitions({data, error}){
        if(data){
            this.options = data.map((r) => ({
                label: r.Location__c ? `${r.Title__c} (${r.Location__c})` : r.Title__c,
                value: r.Id
            }));
        }else if (error){
            this.errorMessage = error?.body?.message || 'Could not load requisitions';
        }
    }

    get isSaveDisabled() {
        return !this.requisitionId || this.isSaving;
    }

    handleChange(event){
       //console.log('combobox change', event.detail.value);
        this.requisitionId = event.detail.value;
        this.errorMessage = undefined;
    }
    handleCancel(){
        this.close();
    }

    async handleCreate(){
        this.isSaving = true;
        this.errorMessage = undefined;
        try{
            const placementId = await createPlacement({
                candidateId: this.candidateId,
                requisitionId: this.requisitionId
            });
            this.close({placementId});
        }catch(e){
            this.errorMessage = e?.body?.message || e?.message || 'could not create placement';
            this.isSaving = false;
        }
    }
}