public with sharing class CandidateController {

    public class ColumnConfig{
        @AuraEnabled public String fieldName;
        @AuraEnabled public String label;
        @AuraEnabled public String type;
        @AuraEnabled public Boolean sortable;
        @AuraEnabled public Decimal displayOrder;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<ColumnConfig> getColumnConfig(){
        List<ColumnConfig> result = new List<ColumnConfig>();
        for(Candidate_Column__mdt m : activeColumns()){
            ColumnConfig c = new ColumnConfig();
            c.fieldName = m.Field_API_Name__c;
            c.label = m.Label__c;
            c.type = String.isBlank(m.Data_Type__c) ? 'text' : m.Data_Type__c;
            c.sortable = m.Sortable__c;
            c.displayOrder = m.Display_Order__c;
            result.add(c);
        }
        return result;
    }

    @AuraEnabled(Cacheable=True)
    public static List<Candidate__c> searchCandidates(String searchTerm, String location){

        Set<String> fields = new Set<String>{'Id', 'Full_Name__c'};
        for(Candidate_Column__mdt m : activeColumns()){
            fields.add(m.Field_API_Name__c);
        }

        // build based query to fetch candidates records
        String query = 'SELECT ' + String.join(new List<String>(fields), ', ') +
        ' FROM Candidate__c'+
        ' WHERE Id != NULL';
        Map<String, Object> bind = new Map<String, Object>();
        // add filter for search term if not blank
        if(!String.isBlank(searchTerm)){
            query += ' AND (First_Name__c LIKE :term OR Last_Name__c LIKE :term OR Email__c LIKE :term)';
            bind.put('term', '%'+ searchTerm.trim() +'%');
        }
        // add filter location if not blank
        if(!String.isBlank(location)){
            query += ' AND Location__c = :location';
            bind.put('location', location);
        }
        // add order by experience and nulls on tail of records with 50 record limit
        Query += ' ORDER BY Experience_years__c DESC'+
                 ' NULLS LAST'+
                 ' LIMIT 50';
        try{
            return Database.queryWithBinds(query, bind, AccessLevel.USER_MODE); // return fired query results List<SObject>
        }catch(Exception e){
            throw new AuraHandledException('Could not load candidates : ' + e.getMessage());
        }

    }

     // Active columns, in admin order, keeping only fields that exist and the user can read
    private static List<Candidate_Column__mdt> activeColumns() {
        Map<String, Schema.SObjectField> known = Schema.SObjectType.Candidate__c.fields.getMap();
        List<Candidate_Column__mdt> result = new List<Candidate_Column__mdt>();
        for (Candidate_Column__mdt m : [
            SELECT Field_API_Name__c, Label__c, Data_Type__c, Sortable__c, Display_Order__c
            FROM Candidate_Column__mdt
            WHERE Is_Active__c = true
            ORDER BY Display_Order__c ASC
        ]) {
            Schema.SObjectField f = known.get(String.valueOf(m.Field_API_Name__c).toLowerCase());
            if (f != null && f.getDescribe().isAccessible()) {
                result.add(m);
            }
        }
        return result;
    }
}