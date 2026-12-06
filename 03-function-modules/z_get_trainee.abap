FUNCTION Z_GET_TRAINEE.
*"----------------------------------------------------------------------
  SELECT SINGLE t_name, t_department, t_salary, t_curency
    FROM ztrainee1
    WHERE t_id = @iv_id
    INTO ( @ev_name, @ev_department, @ev_salary, @ev_curency ).

  IF sy-subrc <> 0.
    RAISE not_found.
  ENDIF.





ENDFUNCTION.
