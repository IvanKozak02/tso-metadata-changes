/************************************************************************************************************************************************
CACompanyResponseClass
*************************************************************************************************************************************************
* @description JSON response class.
PBI No:        
Author:        Jyothi Obillaneni 
************************************************************************************************************************************************/
public class CACompanyResponseClass {
    public String id;
    public String match_status;
    public String ref;
    public String search_term;
    public String  client_ref;
    public String share_url;
    public String created_at;
    public String assignee_id;
    public Object tags;
    public String certificate_url;
    public String code;
    public Object error;
    public Boolean is_succeess;
	public Object salesforce_record_id;
	public Object salesforce_record_UserName;
	public List<String> hits;
}