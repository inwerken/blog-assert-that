CLASS my_constraint DEFINITION.
  PUBLIC SECTION.
    INTERFACES if_constraint.

    TYPES tt_values TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    METHODS constructor
      IMPORTING
        i_values TYPE tt_values.

  PRIVATE SECTION.
    DATA values TYPE tt_values.

    TYPES: BEGIN OF ts_result_detail,
             line TYPE i,
             act  TYPE i,
             exp  TYPE i,
             msg type string,
           END OF ts_result_detail.
    TYPES tt_result_details TYPE SORTED TABLE OF ts_result_detail WITH UNIQUE KEY line.

    DATA result_details TYPE tt_result_details.
ENDCLASS.


CLASS my_constraint IMPLEMENTATION.
  METHOD constructor.
    values = i_values.
  ENDMETHOD.

  METHOD if_constraint~get_description.
    IF result_details IS INITIAL.
      result = VALUE #( ( `all expected values are correct` ) ).
      RETURN.
    ENDIF.

    result = VALUE #( ( `the following values differ from the expected values:` ) ).

    LOOP AT result_details INTO DATA(rd).
      APPEND |line: { rd-line } act: { rd-act } exp: { rd-exp } msg: { rd-msg }| TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_constraint~is_valid.
    DATA items TYPE zcl_demo_transport_costs=>tt_items.

    items = data_object.
    LOOP AT values INTO DATA(value).
      TRY.
          DATA(item) = items[ sy-tabix ].
          IF value <> item-transport_costs.
            INSERT VALUE #( line = sy-tabix
                            act  = item-transport_costs
                            exp  = value
                            msg  = 'values differ' ) INTO TABLE result_details.
          ENDIF.
        CATCH cx_sy_itab_line_not_found.
            INSERT VALUE #( line = sy-tabix
                            act  = item-transport_costs
                            exp  = 0
                            msg  = 'table line does not exist' ) INTO TABLE result_details.
          CONTINUE.
      ENDTRY.
    ENDLOOP.
    IF result_details IS INITIAL.
      result = abap_true.
    ELSE.
      result = abap_false.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
