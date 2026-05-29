CLASS ltcl_costs DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    DATA cut TYPE REF TO zcl_demo_transport_costs.

    METHODS setup.
    METHODS short_distance   FOR TESTING.
    METHODS mid_distance     FOR TESTING.
    METHODS long_distance    FOR TESTING.
    METHODS items_short      FOR TESTING.
    METHODS items_long       FOR TESTING.
    METHODS items_long_total FOR TESTING.
    METHODS items_constraint FOR TESTING.
ENDCLASS.


CLASS ltcl_costs IMPLEMENTATION.
  METHOD short_distance.
    cl_abap_unit_assert=>assert_equals(
        exp = 70
        act = cut->calculate( i_distance = 20 i_weight = 100 ) ).
  ENDMETHOD.

  METHOD long_distance.
    cl_abap_unit_assert=>assert_equals(
        exp = 130
        act = cut->calculate( i_distance = 700 i_weight = 100 ) ).
  ENDMETHOD.

  METHOD mid_distance.
    cl_abap_unit_assert=>assert_equals(
        exp = 70
        act = cut->calculate( i_distance = 70 i_weight = 100 ) ).
  ENDMETHOD.

  METHOD setup.
    cut = NEW zcl_demo_transport_costs( ).
    cut->set_items( VALUE zcl_demo_transport_costs=>tt_items(
                              ( pos = 1 mat = 'A' weight = 100 )
                              ( pos = 2 mat = 'B' weight = 200 )
                              ( pos = 3 mat = 'C' weight = 300 ) ) ).
  ENDMETHOD.

  METHOD items_long.
    DATA(items) = cut->calculate_items( i_distance = 900 ).

    cl_abap_unit_assert=>assert_equals(
        exp = 130
        act = items[ pos = 1 ]-transport_costs ).
    cl_abap_unit_assert=>assert_equals(
        exp = 180
        act = items[ pos = 2 ]-transport_costs ).
    cl_abap_unit_assert=>assert_equals(
        exp = 230
        act = items[ pos = 3 ]-transport_costs ).
  ENDMETHOD.

  METHOD items_long_total.
    DATA(items) = cut->calculate_items( i_distance = 900 ).
    DATA(transport_costs_total) = REDUCE #( INIT cost = 0 FOR line IN items NEXT cost = cost + line-transport_costs ).

    cl_abap_unit_assert=>assert_equals( exp = 540
                                        act = transport_costs_total ).

  ENDMETHOD.

  METHOD items_short.
    DATA(items) = cut->calculate_items( i_distance = 60  ).

    cl_abap_unit_assert=>assert_equals(
        exp = 70
        act = items[ pos = 1 ]-transport_costs ).
    cl_abap_unit_assert=>assert_equals(
        exp = 120
        act = items[ pos = 2 ]-transport_costs ).
    cl_abap_unit_assert=>assert_equals(
        exp = 170
        act = items[ pos = 3 ]-transport_costs ).
  ENDMETHOD.
  METHOD items_constraint.
    DATA(items) = cut->calculate_items( i_distance = 60  ).
    cl_abap_unit_assert=>assert_that(
       act = items
       exp = NEW my_constraint( VALUE #( ( 70 ) ( 120 ) ( 171 ) ) ) ).
  ENDMETHOD.

ENDCLASS.
