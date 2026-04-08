@EndUserText.label: 'Projection View for Attendance'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZC_ATTEND_22AD039 
  provider contract transactional_query
  as projection on ZI_ATTEND_22AD039 
{
  key AttendId,
  
  @Search.defaultSearchElement: true
  StudentId,
  
  @Search.defaultSearchElement: true
  StudentName,
  
  AttendDate,
  Status,
  CreatedBy,
  CreatedAt,
  LastChangedBy,
  LastChangedAt
}
