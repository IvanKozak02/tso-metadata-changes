/************************************************************************************************************************************************
CA Utils
*************************************************************************************************************************************************
* @description Created for generic methods that can be used in the other controllers commonly  
Author:        Jyothi Obillaneni 
Testclass:     CAUtilsTest
************************************************************************************************************************************************/
public class CAUtils {
    /************************************************************************************************************************************************
* @description return the value
* @param record to stores the record
* @param field to stores the field data
* @return string
************************************************************************************************************************************************/    
    public static string getValue(sObject record, String field) {
        String value = '';
        Integer i;
        List<String> valuePath = field.split('\\.');
        system.debug(field);
        system.debug(valuePath);
        for(i = 0; i < valuePath.size() - 1 ; i++){
            record = record.getSobject(valuePath[i]);
        }
        system.debug(record);
        system.debug(valuePath[valuePath.size()-1]);
        value=(String)record.get(valuePath[valuePath.size()-1]);
        return value;
    }
    
}