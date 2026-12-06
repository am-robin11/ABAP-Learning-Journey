*&---------------------------------------------------------------------*
*& Report ZAM_OOP_INTRO_INTERFACE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZAM_OOP_INTRO_INTERFACE.

interface notification.

  methods shownotification.

endinterface.

class sms_notification definition.

  public section.
  interfaces notification.

endclass.

class sms_notification implementation.

  method notification~shownotification.

    write:/ 'SMS notification'.

  endmethod.

endclass.

class push_notification definition.

  public section.
  interfaces notification.

endclass.

class push_notification implementation.

 method notification~shownotification.

   write:/ 'Push notification'.

 endmethod.

endclass.

start-of-selection.
data(ob_sms) = new sms_notification( ).




ob_sms->notification~shownotification( ).
