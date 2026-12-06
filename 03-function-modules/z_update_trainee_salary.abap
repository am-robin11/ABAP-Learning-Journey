FUNCTION Z_UPDATE_TRAINEE_SALARY.
*"----------------------------------------------------------------------
  IF iv_new_salary <= 0.
    RAISE invalid_salary.
  ENDIF.

  UPDATE ztrainee1
    SET t_salary = @iv_new_salary
    WHERE t_id   = @iv_id.

  IF sy-subrc <> 0.
    RAISE not_found.
  ENDIF.
*"----------------------------------------------------------------------





ENDFUNCTION.
