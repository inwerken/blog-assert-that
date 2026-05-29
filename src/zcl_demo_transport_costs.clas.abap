CLASS zcl_demo_transport_costs DEFINITION
  PUBLIC FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    TYPES: BEGIN OF ts_item,
             pos             TYPE posnr,
             mat             TYPE matnr,
             weight          TYPE i,
             transport_costs TYPE i,
           END OF ts_item,
           tt_items TYPE SORTED TABLE OF ts_item WITH UNIQUE KEY pos.

    METHODS set_items
      IMPORTING
        i_items TYPE tt_items.

    "! <p class="shorttext synchronized">Calculate transport costs for items</p>
    "!
    "! @parameter i_distance | <p class="shorttext synchronized">Distance in KM</p>
    "! @parameter c_items    | <p class="shorttext synchronized">item table: Field TRANSPORT_COST will be updated</p>
    METHODS calculate_items
      IMPORTING
        i_distance    TYPE i
      RETURNING
        VALUE(result) TYPE tt_items.

    "! <p class="shorttext synchronized">calculate transport costs by weight and distance</p>
    "!
    "! @parameter result      | <p class="shorttext synchronized">Transport costs in EUR</p>
    "! @parameter iv_distance | <p class="shorttext synchronized">Distance in KM</p>
    "! @parameter iv_weight   | <p class="shorttext synchronized">Weight in KG</p>
    METHODS calculate
      IMPORTING
        i_distance    TYPE i
        i_weight      TYPE i
      RETURNING
        VALUE(result) TYPE i.

  PRIVATE SECTION.
    DATA items TYPE tt_items.
ENDCLASS.


CLASS zcl_demo_transport_costs IMPLEMENTATION.
  METHOD calculate.
    result = i_weight * '0.5' + COND #( WHEN i_distance < 100                       THEN 20
                                        WHEN i_distance >= 100 AND i_distance < 500 THEN 50
                                        ELSE                                             80 ).
  ENDMETHOD.

  METHOD calculate_items.
    LOOP AT items ASSIGNING FIELD-SYMBOL(<item>).
      INSERT VALUE #( pos             = <item>-pos
                      mat             = <item>-mat
                      weight          = <item>-weight
                      transport_costs = calculate(
                                            i_distance = i_distance
                                            i_weight   = <item>-weight ) )
             INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.

  METHOD set_items.
    items = i_items.
  ENDMETHOD.
ENDCLASS.
