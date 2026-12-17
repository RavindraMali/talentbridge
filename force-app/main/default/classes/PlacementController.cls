public with sharing class PlacementController {
    
    @AuraEnabled(cacheable=true)
    public static List<Job_Requisition__c> getOpenRequisitions(){
        return [SELECT Id, Title__c, Location__c
                FROM Job_Requisition__c
                WHERE Status__c = 'Open'
                WITH USER_MODE
                ORDER BY Open_Date__c DESC
                LIMIT 50];
    }

    @AuraEnabled
    public static Id createPlacement(Id candidateId, Id requisitionId){
        Placement__c p = new Placement__c(
            Candidate__c = candidateId,
            Job_Requisition__c = requisitionId,
            Stage__c = 'Applied',
            Applied_Date__c = Date.today()
        );
        try{
            insert as user p;
            return p.Id;
        }catch(DmlException e){
            throw new AuraHandledException(e.getDmlMessage(0));
        }catch(Exception e){
            throw new AuraHandledException(e.getMessage());
        }
    }
}