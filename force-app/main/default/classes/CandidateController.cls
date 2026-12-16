public with sharing class CandidateController {
    
    @AuraEnabled(Cacheable=True)
    public static List<Candidate__c> searchCandidates(String searchTerm, String location){
        // build based query to fetch candidates records
        String query = 'SELECT Id, Full_Name__c, Email__c, Location__c, Skill__c, Experience_Years__c, Status__c ' +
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
}