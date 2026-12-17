import { LightningElement, wire } from 'lwc';
import {getObjectInfo, getPicklistValues} from 'lightning/uiObjectInfoApi';
import CANDIDATE_OBJECT from '@salesforce/schema/Candidate__c';
import LOCATION_FIELD from '@salesforce/schema/Candidate__c.Location__c';
import searchCandidates from '@salesforce/apex/CandidateController.searchCandidates';
import getColumnConfig from '@salesforce/apex/CandidateController.getColumnConfig';
const DEBOUNCE_MS = 300;
const STORAGE_KEY = 'talentbridge.candidateSearch.columns';

export default class CandidateSearch extends LightningElement {

    appName = "Talent Bridge";
    error;
    isLoading = false;
    candidates =[];

    searchTerm = '';
    _debounceTimer;

    location = '';
    locationOptions = [];

    connectedCallback(){
        this.loadCandidates();
    }

    showSettings = false;
    draftFields = []; // edits inside the settings panel, not applied until save

    sortedBy;
    sortedDirection = 'asc';
    
    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        this.candidates = this.sortData(this.candidates);
    }

    sortData(rows) {
        const dir = this.sortedDirection === 'asc' ? 1 : -1;
        const key = this.sortedBy;
        return [...rows].sort((a, b) => {
            const x = a[key];
            const y = b[key];
            if (x === undefined || x === null) return 1;
            if (y === undefined || y === null) return -1;
            if (typeof x === 'number' && typeof y === 'number') return (x - y) * dir;
            return String(x).localeCompare(String(y)) * dir;
        });
    }

    // columns = [
    //     { label: 'Name', fieldName: 'Full_Name__c'},
    //     { label: 'Email', fieldName: 'Email__c', type: 'email'},
    //     { label: 'Location', fieldName: 'Location__c'},
    //     { label: 'Experience (yrs)', fieldName: 'Experience_Years__c', type: 'number'}
    // ];
    allColumns = []; // every active column from metadata, in admin order
    visibleFields = []; // field names the user wants, in the user's order
    
    @wire(getColumnConfig)
    wiredColumns({data, error}){
        if(data){
            this.allColumns = data;
            this.visibleFields = data.map((c) => c.fieldName);
        }else if(error){
            this.error = this.reduceError(error);
        }
    }

    get columns(){
        return this.visibleFields
        .map((f)=> this.allColumns.find((c) => c.fieldName === f))
        .filter(Boolean)
        .map((c)=> ({
            label: c.label,
            fieldName: c.fieldName,
            type: c.type,
            sortable: c.sortable
        }));
    }

    @wire(getObjectInfo, {objectApiName: CANDIDATE_OBJECT})
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: LOCATION_FIELD
    })
    wiredLocation({data, error}){
        if(data){
            this.locationOptions = [
                { label: 'All Options', value: ''}, ...data.values];
        }else if(error){
            this.error = this.reduceError(error);
        }
    }
    handleLocationChanges(event){
        this.location = event.target.value;
        this.loadCandidates();
    }
    // candidates = [
    //     { Id: '1', Full_Name__c: 'Asha Patel', Email__c: 'asha@example.com', Location__c: 'Pune', Experience_Years__c:3},
    //     { Id: '2', Full_Name__c: 'jay Patel', Email__c: 'jay@example.com', Location__c: 'Ahmedabad', Experience_Years__c:3}
    // ];
    // stale-response guard 
    _requestId = 0;
    
    async loadCandidates(){
        const requestId = ++this._requestId;
         this.isLoading = true;
         this.error = undefined;
         try{
            const result = await searchCandidates({ 
                searchTerm: this.searchTerm, location: this.location
             });
             if(requestId !== this._requestId) return;
            this.candidates = this.sortedBy ? this.sortData(result) : result;
         }catch(e){
            if(requestId !== this._requestId) return;
            this.candidates =[];
            this.error = this.reduceError(e);
         }finally{
            if(requestId === this._requestId) this.isLoading = false;
         }
    }

    get hasNoResults(){
        return !this.isLoading && !this.error && this.candidates.length === 0;
    }
    
    reduceError(e){
        return e?.body?.message || e?.message || 'nknown error';
    }

    // search box with debouncing
    handleSearchChange(event){
        const value = event.target.value;
        clearTimeout(this._debounceTimer);
        this._debounceTimer = setTimeout(()=>{ 
            this.searchTerm = value;
            this.loadCandidates();
        }, DEBOUNCE_MS);
    }

    disconnectedCallback(){
        clearTimeout(this._debounceTimer);
    }
}
