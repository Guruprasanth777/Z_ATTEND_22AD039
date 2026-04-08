" 1. Global buffer to hold data during the interaction phase
CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    CLASS-DATA: mt_insert TYPE TABLE OF zatt_22ad039,
                mt_update TYPE TABLE OF zatt_22ad039,
                mt_delete TYPE TABLE OF zatt_22ad039.
ENDCLASS.

" 2. Handler Class for the Interaction Phase
CLASS lhc_Attendance DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Attendance RESULT result.
    METHODS create FOR MODIFY IMPORTING entities FOR CREATE Attendance.
    METHODS update FOR MODIFY IMPORTING entities FOR UPDATE Attendance.
    METHODS delete FOR MODIFY IMPORTING keys FOR DELETE Attendance.
    METHODS read FOR READ IMPORTING keys FOR READ Attendance RESULT result.
    METHODS lock FOR LOCK IMPORTING keys FOR LOCK Attendance.
ENDCLASS.

CLASS lhc_Attendance IMPLEMENTATION.
  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD create.
    LOOP AT entities INTO DATA(ls_entity).
      DATA(ls_insert) = CORRESPONDING zatt_22ad039( ls_entity MAPPING FROM ENTITY ).
      TRY.
          ls_insert-attend_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
      ENDTRY.
      GET TIME STAMP FIELD ls_insert-created_at.
      ls_insert-created_by = sy-uname.

      " --- FIX: Add to Buffer instead of writing to Database ---
      APPEND ls_insert TO lcl_buffer=>mt_insert.

      APPEND VALUE #( %cid      = ls_entity-%cid
                      AttendId  = ls_insert-attend_id ) TO mapped-attendance.
    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities INTO DATA(ls_entity).
      SELECT SINGLE * FROM zatt_22ad039 WHERE attend_id = @ls_entity-AttendId INTO @DATA(ls_db).
      IF sy-subrc = 0.
        IF ls_entity-%control-StudentId = if_abap_behv=>mk-on. ls_db-student_id = ls_entity-StudentId. ENDIF.
        IF ls_entity-%control-StudentName = if_abap_behv=>mk-on. ls_db-student_name = ls_entity-StudentName. ENDIF.
        IF ls_entity-%control-AttendDate = if_abap_behv=>mk-on. ls_db-attend_date = ls_entity-AttendDate. ENDIF.
        IF ls_entity-%control-Status = if_abap_behv=>mk-on. ls_db-status = ls_entity-Status. ENDIF.

        GET TIME STAMP FIELD ls_db-last_changed_at.
        ls_db-last_changed_by = sy-uname.

        " --- FIX: Add to Buffer instead of writing to Database ---
        APPEND ls_db TO lcl_buffer=>mt_update.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys INTO DATA(ls_key).
      " --- FIX: Add to Buffer instead of writing to Database ---
      APPEND VALUE #( attend_id = ls_key-AttendId ) TO lcl_buffer=>mt_delete.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    SELECT * FROM zatt_22ad039 FOR ALL ENTRIES IN @keys
      WHERE attend_id = @keys-AttendId
      INTO TABLE @DATA(lt_db).
    result = CORRESPONDING #( lt_db MAPPING TO ENTITY ).
  ENDMETHOD.

  METHOD lock.
  ENDMETHOD.
ENDCLASS.

" 3. Saver Class for the Save Sequence
CLASS lsc_Attendance DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS finalize REDEFINITION.
    METHODS check_before_save REDEFINITION.
    METHODS save REDEFINITION.
    METHODS cleanup REDEFINITION.
ENDCLASS.

CLASS lsc_Attendance IMPLEMENTATION.
  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.
    " --- FIX: Actually write to the Database here ---
    IF lcl_buffer=>mt_insert IS NOT INITIAL.
      INSERT zatt_22ad039 FROM TABLE @lcl_buffer=>mt_insert.
    ENDIF.
    IF lcl_buffer=>mt_update IS NOT INITIAL.
      UPDATE zatt_22ad039 FROM TABLE @lcl_buffer=>mt_update.
    ENDIF.
    IF lcl_buffer=>mt_delete IS NOT INITIAL.
      DELETE zatt_22ad039 FROM TABLE @lcl_buffer=>mt_delete.
    ENDIF.

    " Clear the buffer after successful save
    CLEAR: lcl_buffer=>mt_insert, lcl_buffer=>mt_update, lcl_buffer=>mt_delete.
  ENDMETHOD.

  METHOD cleanup.
    " Clear the buffer if the transaction is cancelled
    CLEAR: lcl_buffer=>mt_insert, lcl_buffer=>mt_update, lcl_buffer=>mt_delete.
  ENDMETHOD.
ENDCLASS.
