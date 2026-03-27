
CLASS lsc_YI_TRAVEL_EUG_M DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_YI_TRAVEL_EUG_M IMPLEMENTATION.

  METHOD save_modified.

    DATA : lt_travel_log TYPE STANDARD TABLE OF ylog_travel_m.
    DATA : lt_travel_log_c TYPE STANDARD TABLE OF ylog_travel_m.
    DATA : lt_travel_log_u TYPE STANDARD TABLE OF ylog_travel_m.

    IF create-yi_travel_eug_m IS NOT INITIAL.
      lt_travel_log = CORRESPONDING #( create-yi_travel_eug_m ).

      LOOP AT lt_travel_log ASSIGNING FIELD-SYMBOL(<ls_travel_log>).
        <ls_travel_log>-changing_operation = 'CREATE'.
        GET TIME STAMP FIELD <ls_travel_log>-created_at.

        READ TABLE create-yi_travel_eug_m ASSIGNING FIELD-SYMBOL(<ls_travel>)
                           WITH TABLE KEY entity
                           COMPONENTS TravelId = <ls_travel_log>-travelid.
        IF sy-subrc IS INITIAL.

          IF <ls_travel>-%control-BookingFee = cl_abap_behv=>flag_changed.
            <ls_travel_log>-changed_field_name = 'Booking Fee'.
            <ls_travel_log>-changed_value = <ls_travel>-BookingFee.
            TRY.
                <ls_travel_log>-change_id = cl_system_uuid=>create_uuid_x16_static( ).
              CATCH cx_uuid_error.

            ENDTRY.
            APPEND <ls_travel_log> TO lt_travel_log_c.
          ENDIF.

          IF <ls_travel>-%control-OverallStatus = cl_abap_behv=>flag_changed.
            <ls_travel_log>-changed_field_name = 'Overall Status'.
            <ls_travel_log>-changed_value = <ls_travel>-OverallStatus.
            TRY.
                <ls_travel_log>-change_id = cl_system_uuid=>create_uuid_x16_static( ).
              CATCH cx_uuid_error.

            ENDTRY.
            APPEND <ls_travel_log> TO lt_travel_log_c.
          ENDIF.
        ENDIF.


      ENDLOOP.

      INSERT ylog_travel_m FROM TABLE @lt_travel_log_c.
    ENDIF.


    IF update-yi_travel_eug_m IS NOT INITIAL.

      lt_travel_log = CORRESPONDING #( update-yi_travel_eug_m ).

      LOOP AT update-yi_travel_eug_m ASSIGNING FIELD-SYMBOL(<ls_log_update>).

        ASSIGN lt_travel_log[ travelid = <ls_log_update>-travelid ] TO FIELD-SYMBOL(<ls_log_u>).

        <ls_log_u>-changing_operation = 'UPDATE'.
        GET TIME STAMP FIELD <ls_log_u>-created_at.

        IF <ls_log_update>-%control-CustomerId = if_abap_behv=>mk-on.

          <ls_log_u>-changed_value = <ls_log_update>-CustomerId.
          TRY.
              <ls_log_u>-change_id = cl_system_uuid=>create_uuid_x16_static( ).
            CATCH cx_uuid_error.

          ENDTRY.
          <ls_log_u>-changed_field_name = 'CustomerID'.
          APPEND <ls_log_u> TO lt_travel_log_u.

        ENDIF.

        IF <ls_log_update>-%control-Description = if_abap_behv=>mk-on.

          <ls_log_u>-changed_value = <ls_log_update>-Description.
          TRY.
              <ls_log_u>-change_id = cl_system_uuid=>create_uuid_x16_static( ).
            CATCH cx_uuid_error.

          ENDTRY.
          <ls_log_u>-changed_field_name = 'Description'.
          APPEND <ls_log_u> TO lt_travel_log_u.

        ENDIF.

      ENDLOOP.

      INSERT ylog_travel_m FROM TABLE @lt_travel_log_u.

    ENDIF.


    IF delete-yi_travel_eug_m IS NOT INITIAL.

      lt_travel_log = CORRESPONDING #( delete-yi_travel_eug_m ).
      LOOP AT lt_travel_log ASSIGNING FIELD-SYMBOL(<ls_log_del>).
        <ls_log_del>-changing_operation = 'DELETE'.
        GET TIME STAMP FIELD <ls_log_del>-created_at.

        TRY.
            <ls_log_del>-change_id = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
        ENDTRY.

      ENDLOOP.

      INSERT ylog_travel_m FROM TABLE @lt_travel_log.
    ENDIF.

**********************************************************************************
    DATA:lt_book_suppl TYPE STANDARD TABLE OF ybooksuppl_eug_m.
    IF create-yi_booksuppl_eug_m IS NOT INITIAL.

      lt_book_suppl = VALUE #( FOR ls_booksup IN create-yi_booksuppl_eug_m (
                                travel_id = ls_booksup-TravelId
                                booking_id = ls_booksup-BookingId
                                booking_supplement_id = ls_booksup-BookingSupplementId
                                supplement_id = ls_booksup-SupplementId
                                price = ls_booksup-Price
                                currency_code = ls_booksup-CurrencyCode
                                last_changed_at = ls_booksup-LastChangedAt
                              ) ).

      INSERT ybooksuppl_eug_m FROM TABLE @lt_book_suppl.
    ENDIF.

    IF update-yi_booksuppl_eug_m IS NOT INITIAL.

      lt_book_suppl = VALUE #( FOR ls_booksup IN update-yi_booksuppl_eug_m (
                                travel_id = ls_booksup-TravelId
                                booking_id = ls_booksup-BookingId
                                booking_supplement_id = ls_booksup-BookingSupplementId
                                supplement_id = ls_booksup-SupplementId
                                price = ls_booksup-Price
                                currency_code = ls_booksup-CurrencyCode
                                last_changed_at = ls_booksup-LastChangedAt
                              ) ).

      UPDATE ybooksuppl_eug_m FROM TABLE @lt_book_suppl.
    ENDIF.

    IF delete-yi_booksuppl_eug_m IS NOT INITIAL.

      lt_book_suppl = VALUE #( FOR ls_del IN delete-yi_booksuppl_eug_m (
                                travel_id = ls_del-TravelId
                                booking_id = ls_del-BookingId
                                booking_supplement_id = ls_del-BookingSupplementId
                              ) ).

      DELETE ybooksuppl_eug_m FROM TABLE @lt_book_suppl.
    ENDIF.


  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_YI_TRAVEL_eug_M DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR YI_TRAVEL_eug_M RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR YI_TRAVEL_eug_M RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR YI_TRAVEL_eug_M RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE YI_TRAVEL_eug_M.

    METHODS earlynumbering_cba_Booking FOR NUMBERING
      IMPORTING entities FOR CREATE YI_TRAVEL_eug_M\_Booking.

    METHODS acceptTravel FOR MODIFY
      IMPORTING keys FOR ACTION YI_TRAVEL_eug_M~acceptTravel RESULT result.

    METHODS copyTravel FOR MODIFY
      IMPORTING keys FOR ACTION YI_TRAVEL_eug_M~copyTravel.

    METHODS recalcTotPrice FOR MODIFY
      IMPORTING keys FOR ACTION YI_TRAVEL_eug_M~recalcTotPrice.

    METHODS rejectTravel FOR MODIFY
      IMPORTING keys FOR ACTION YI_TRAVEL_eug_M~rejectTravel RESULT result.

    METHODS calculateTotalPrice FOR DETERMINE ON MODIFY
      IMPORTING keys FOR YI_TRAVEL_eug_M~calculateTotalPrice.

    METHODS validateBookingFee FOR VALIDATE ON SAVE
      IMPORTING keys FOR YI_TRAVEL_eug_M~validateBookingFee.

    METHODS validateCurrencyCode FOR VALIDATE ON SAVE
      IMPORTING keys FOR YI_TRAVEL_eug_M~validateCurrencyCode.

    METHODS validateCustomer FOR VALIDATE ON SAVE
      IMPORTING keys FOR YI_TRAVEL_eug_M~validateCustomer.

    METHODS validateDates FOR VALIDATE ON SAVE
      IMPORTING keys FOR YI_TRAVEL_eug_M~validateDates.

    METHODS validateStatus FOR VALIDATE ON SAVE
      IMPORTING keys FOR YI_TRAVEL_eug_M~validateStatus.

ENDCLASS.

CLASS lhc_YI_TRAVEL_eug_M IMPLEMENTATION.

  METHOD get_instance_features.
    READ ENTITIES OF YI_TRAVEL_eug_M IN LOCAL MODE
    ENTITY YI_TRAVEL_eug_M
    FIELDS ( TravelId OverallStatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel).

    result = VALUE #( FOR ls_travel IN lt_travel
                       ( %tky = ls_travel-%tky
                         %features-%action-acceptTravel = COND #( WHEN ls_travel-OverallStatus = 'A'
                                                                  THEN if_abap_behv=>fc-o-disabled
                                                                  ELSE if_abap_behv=>fc-o-enabled )
                         %features-%action-rejectTravel = COND #( WHEN ls_travel-OverallStatus = 'X'
                                                                  THEN if_abap_behv=>fc-o-disabled
                                                                  ELSE if_abap_behv=>fc-o-enabled )
                         %features-%assoc-_Booking = COND #( WHEN ls_travel-OverallStatus = 'X'
                                                             THEN if_abap_behv=>fc-o-disabled
                                                                  ELSE if_abap_behv=>fc-o-enabled )
                        )
     ).

  ENDMETHOD.

  METHOD get_instance_authorizations.

  ENDMETHOD.

  METHOD get_global_authorizations.

  ENDMETHOD.

  METHOD earlynumbering_create.
    DATA(lt_entities) = entities.

    DELETE lt_entities WHERE TravelId IS NOT INITIAL.

    TRY.
        cl_numberrange_runtime=>number_get(
          EXPORTING
*          ignore_buffer     =
            nr_range_nr       = '01'
            object            = '/DMO/TRV_M'
            quantity          = CONV #( lines( lt_entities ) )
*          subobject         =
*          toyear            =
          IMPORTING
            number            = DATA(lv_latest_num)
            returncode        = DATA(lv_code)
            returned_quantity = DATA(lv_qty)
        ).


      CATCH cx_nr_object_not_found.
      CATCH cx_number_ranges INTO DATA(lo_error).

        LOOP AT lt_entities INTO DATA(ls_entities).
          APPEND VALUE #( %cid = ls_entities-%cid
                          %key = ls_entities-%key )
                          TO failed-yi_travel_eug_m.

          APPEND VALUE #( %cid = ls_entities-%cid
                          %key = ls_entities-%key
                          %msg = lo_error )
                          TO reported-yi_travel_eug_m.

        ENDLOOP.
        EXIT.

    ENDTRY.

    ASSERT lv_qty = lines( lt_entities ).
*    daTA:lt_travel_eug_m tYPE tABLE FOR maPPED eARLY yi_travel_eug_m,
*         ls_travel_eug_m liKE lINE OF lt_travel_eug_m.

    DATA(lv_curr_num) = lv_latest_num - lv_qty.

    LOOP AT lt_entities INTO ls_entities.
*      lv_curr_num = lv_curr_num + 1.
*      ls_travel_eug_m = vALUE #( %cid = ls_entities-%cid
*                                 TravelId = lv_curr_num  ).
*      appEND ls_travel_eug_m to mapped-yi_travel_eug_m.

      APPEND VALUE #( %cid = ls_entities-%cid
                      TravelId = lv_curr_num  )
                      TO mapped-yi_travel_eug_m.
    ENDLOOP.


  ENDMETHOD.

  METHOD earlynumbering_cba_Booking.
    DATA:lv_max_booking TYPE /dmo/booking_id.

    READ ENTITIES OF YI_TRAVEL_eug_M IN LOCAL MODE
    ENTITY YI_TRAVEL_eug_M BY \_Booking
    FROM CORRESPONDING #( entities )
    LINK DATA(lt_link_data).

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_group_entity>) GROUP BY <ls_group_entity>-TravelId.
      lv_max_booking = REDUCE #( INIT lv_max = CONV /dmo/booking_id( 0 )
                                FOR ls_link IN lt_link_data USING KEY entity
                                WHERE ( source-TravelId = <ls_group_entity>-TravelId )
                                NEXT lv_max = COND /dmo/booking_id( WHEN lv_max < ls_link-target-BookingId
                                                                   THEN ls_link-target-Bookingid
                                                                    ELSE lv_max ) ).

      lv_max_booking = REDUCE #( INIT lv_max = lv_max_booking
                                 FOR ls_entity IN entities USING KEY entity
                                 WHERE ( TravelId = <ls_group_entity>-TravelId )
                                 FOR ls_booking IN ls_entity-%target
                                 NEXT lv_max = COND /dmo/booking_id( WHEN lv_max < ls_booking-BookingId
                                                                     THEN ls_booking-BookingId
                                                                     ELSE lv_max  )
       ).

      LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_entities>) USING KEY entity
                                   WHERE Travelid = <ls_group_entity>-TravelId.

        LOOP AT <ls_entities>-%target ASSIGNING FIELD-SYMBOL(<ls_booking>).
          APPEND CORRESPONDING #( <ls_booking> ) TO mapped-yi_booking_eug_m
          ASSIGNING FIELD-SYMBOL(<ls_new_map_book>).

          IF <ls_booking>-BookingId IS INITIAL.
            lv_max_booking += 10.
            <ls_new_map_book>-BookingId = lv_max_booking.
          ENDIF.

        ENDLOOP.

      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD acceptTravel.

    MODIFY ENTITIES OF YI_TRAVEL_eug_M IN LOCAL MODE
    ENTITY YI_TRAVEL_eug_M
    UPDATE FIELDS ( OverallStatus )
    WITH VALUE #( FOR ls_keys IN keys ( %tky = ls_keys-%tky
                                        OverallStatus = 'A' )  ).

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result).

    result = VALUE #( FOR ls_result IN lt_result ( %tky = ls_result-%tky
                                                   %param = ls_result ) ).

  ENDMETHOD.

  METHOD copyTravel.

    DATA:it_travel           TYPE TABLE FOR CREATE yi_travel_eug_m,
         it_booking_cba      TYPE TABLE FOR CREATE yi_travel_eug_m\_Booking,
         it_bookingsuppl_cba TYPE TABLE FOR CREATE yi_booking_eug_m\_Bookingsuppl.

    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_wo_cid>) WITH KEY %cid = ' '.
    ASSERT <ls_wo_cid> IS NOT ASSIGNED.

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel_r)
    FAILED DATA(lt_failed).

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m BY \_Booking
    ALL FIELDS WITH CORRESPONDING #( lt_travel_r )
    RESULT DATA(lt_booking_r).

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_booking_eug_m BY \_Bookingsuppl
    ALL FIELDS WITH CORRESPONDING #( lt_booking_r )
    RESULT DATA(lt_bookingsupp_r).

    LOOP AT lt_travel_r ASSIGNING FIELD-SYMBOL(<ls_travel_r>).

      APPEND VALUE #( %cid = keys[ KEY entity TravelId = <ls_travel_r>-TravelId ]-%cid
                      %data = CORRESPONDING #( <ls_travel_r> EXCEPT TravelId )
      ) TO it_travel ASSIGNING FIELD-SYMBOL(<ls_travel>).
* keys 에는 copy travel action으로 넘어온 행 선택한 정보가 오는데, travelid 뿐 아니라 cid도 같이 넘어온다. 이 값을 사용한다.
* it_travel에는 cid를 keys의 cid를 사용하고 실제 data는 root여서 key 와 target으로 구분이 안되어있는데, 생성할 travelid는 빼고 복사해서 넣어준다.
      <ls_travel>-BeginDate = cl_abap_context_info=>get_system_date( ).
      <ls_travel>-EndDate = cl_abap_context_info=>get_system_date( ) + 30.
      <ls_travel>-OverallStatus = 'O'.

      APPEND VALUE #( %cid_ref = <ls_travel>-%cid )
      TO it_booking_cba ASSIGNING FIELD-SYMBOL(<ls_booking>).

      LOOP AT lt_booking_r ASSIGNING FIELD-SYMBOL(<ls_booking_r>) USING KEY entity
                       WHERE TravelId = <ls_travel_r>-TravelId.
* it_booking_cba에는 cba여서 key부분과 target으로 나누어져 있는데, 키부분인 cid_ref에는 it_travel의 cid를 넣어주고, key부분의 또다른 필드인 travelid는 빈채로 둔다
* 이것은 cba인데, root의 travel에 아직 travelid가 없기 때문이다.
* 생성할 data인 target에서는 cid를 travel의 cid에 bookingid를 붙이고, travelid는 root에서도 없으므로 비우고, booking은 numbering자동 채번이 아니므로 복사원본 값을 넣어준다.
        APPEND VALUE #(  %cid = <ls_travel>-%cid && <ls_booking_r>-BookingId
                         %data = CORRESPONDING #( <ls_booking_r> EXCEPT TravelId )
        ) TO <ls_booking>-%target ASSIGNING FIELD-SYMBOL(<ls_booking_n>).

        <ls_booking_n>-BookingStatus = 'N'.

        APPEND VALUE #( %cid_ref = <ls_booking_n>-%cid )
        TO it_bookingsuppl_cba ASSIGNING FIELD-SYMBOL(<ls_bookingsupp>).

        LOOP AT lt_bookingsupp_r ASSIGNING FIELD-SYMBOL(<ls_bookingsupp_r>) USING KEY entity
                                      WHERE TravelId = <ls_travel_r>-TravelId
                                        AND BookingId = <ls_booking_r>-BookingId.

* it_bookingsuppl_cba에는 key 부분과 data가 들어가는 target 부분이 있는데, key부분에는 cid_ref에 이전의 booking의 target에서 넣어준 cid를 넣어주고
* 나머지 travel, bookingd는 비워둔다.(이건 cba이기 때문에 가지는 연결고리임)
* 그리고 실제 저장될 data가 들어가는 target에는 travelid와 bookingid는 비워주고 supplID만 값을 넣어준다. 이전 키값은 상위 노드가 만들어지면서 자동으로 채워진다.
* 그래서 travelid와 bookingid는 except한 것임
          APPEND VALUE #( %cid = <ls_travel>-%cid && <ls_booking_r>-BookingId && <ls_bookingsupp_r>-BookingSupplementId
                          %data = CORRESPONDING #( <ls_bookingsupp_r> EXCEPT TravelId BookingId )
              )  TO <ls_bookingsupp>-%target.

        ENDLOOP.

* 즉, cba로 생성하는 key부분 즉 link되는 부분은 cid_ref에만 상위것을 넣어주고, link할 key들의 정보는 넣어주지 않는다. 이번에 link를 만들 것이므로
* link정보는 취초 cid->cid_ref->cid_ref로 연결고리가 자동으로 연결되고,
* 실제 data가 들어가는 target에서는 travel에서는 travel값 없이, booking에서는 travel값 없고 booking값 있게, bookingsup에서는 travel, booking없고 supp값만 있게 한다.
* 즉 상위키에 해당하는 곳은 link정보에 의해 자동으로 만들어주므로 넣지 않고, 자기자신의 key만 넣어주는데, root인 travel은 early numbering하므로 여기서 넣어줄 필요없고,
* 나머지는 복사생성이므로 여기서 필요한 키값을 넣어주는 것이고, 복사생성이 아닌 일반적인 경우는 managed이므로 시스템이 한다.
* 단 bookingsupp는 unmanaged save를 했으므로 거기서 저장되지만, 실제 채번까지 시스템이 다 해서 넘겨줌(save modified에서)
      ENDLOOP.


    ENDLOOP.

* travel에선, key인 travelid는 안넘기고, booking에서는 travelid안넘기고 bookingid넘기고, bookingsupp에서는 travel, bookindid는 안넘기고 supplid만 넘기는
* 이유가 위에서 target에 그렇게 넣어서임.
    MODIFY ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    CREATE FIELDS (  AgencyId CustomerId BeginDate EndDate BookingFee TotalPrice CurrencyCode OverallStatus Description )
    WITH it_travel

    ENTITY yi_travel_eug_m
    CREATE BY \_Booking
    FIELDS ( BookingId BookingDate CustomerId CarrierId ConnectionId FlightDate FlightPrice CurrencyCode BookingStatus  )
    WITH it_booking_cba

    ENTITY yi_booking_eug_m
    CREATE BY \_Bookingsuppl
    FIELDS ( BookingSupplementId SupplementId Price CurrencyCode  )
    WITH it_bookingsuppl_cba
    MAPPED DATA(it_mapped).

    mapped-yi_travel_eug_m = it_mapped-yi_travel_eug_m.

  ENDMETHOD.

  METHOD recalcTotPrice.

    TYPES:BEGIN OF ty_total,
            price TYPE /dmo/total_price,
            curr  TYPE /dmo/currency_code,
          END OF ty_total.
    DATA:lt_total      TYPE TABLE OF ty_total,
         lv_conv_price TYPE ty_total-price.

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    FIELDS ( BookingFee CurrencyCode )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel).

    DELETE lt_travel WHERE currencycode IS INITIAL.

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m BY \_Booking
    FIELDS ( FlightPrice CurrencyCode )
    WITH CORRESPONDING #( lt_travel )
    RESULT DATA(lt_booking).

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_booking_eug_m BY \_Bookingsuppl
    FIELDS ( Price CurrencyCode )
    WITH CORRESPONDING #( lt_booking )
    RESULT DATA(lt_bookingsupp).

    LOOP AT lt_travel ASSIGNING FIELD-SYMBOL(<ls_travel>).
      lt_total = VALUE #( ( price = <ls_travel>-BookingFee curr = <ls_travel>-CurrencyCode ) ).

      LOOP AT lt_booking ASSIGNING FIELD-SYMBOL(<ls_booking>) USING KEY entity
                      WHERE TravelId = <ls_travel>-TravelId
                        AND CurrencyCode IS NOT INITIAL.

        APPEND VALUE #( price = <ls_booking>-FlightPrice curr = <ls_booking>-CurrencyCode )
        TO lt_total.

        LOOP AT lt_bookingsupp ASSIGNING FIELD-SYMBOL(<ls_booksupp>) USING KEY entity
                    WHERE TravelId = <ls_booking>-TravelId
                      AND BookingId = <ls_booking>-BookingId
                      AND currencycode IS NOT INITIAL.

          APPEND VALUE #( price = <ls_booksupp>-price curr = <ls_booksupp>-currencyCode )
          TO lt_total.

        ENDLOOP.

      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).
        IF <ls_total>-curr = <ls_travel>-CurrencyCode.
          lv_conv_price = <ls_total>-price.
        ELSE.
          /dmo/cl_flight_amdp=>convert_currency(
            EXPORTING
              iv_amount               = <ls_total>-price
              iv_currency_code_source = <ls_total>-curr
              iv_currency_code_target = <ls_travel>-CurrencyCode
              iv_exchange_rate_date   = cl_abap_context_info=>get_system_date( )
            IMPORTING
              ev_amount               = lv_conv_price
          ).

        ENDIF.

        <ls_travel>-TotalPrice = <ls_travel>-TotalPrice + lv_conv_price.
      ENDLOOP.

    ENDLOOP.

    MODIFY ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    UPDATE FIELDS ( TotalPrice )
    WITH CORRESPONDING #( lt_travel ).


  ENDMETHOD.

  METHOD rejectTravel.
    MODIFY ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    UPDATE FIELDS ( OverallStatus )
    WITH VALUE #( FOR ls_keys IN keys ( %tky = ls_keys-%tky
                                        OverallStatus = 'X'  ) ).

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_result).

    result = VALUE #( FOR ls_result IN lt_result ( %tky = ls_result-%tky
                                                   %param = ls_result ) ).


  ENDMETHOD.

  METHOD calculateTotalPrice.

    MODIFY ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    EXECUTE recalcTotPrice
    FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD validateBookingFee.
  ENDMETHOD.

  METHOD validateCurrencyCode.
  ENDMETHOD.

  METHOD validateCustomer.

    READ ENTITY IN LOCAL MODE yi_travel_eug_m
    FIELDS ( CustomerId )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travel).

    DATA:lt_cust TYPE SORTED TABLE OF /dmo/customer WITH UNIQUE KEY customer_id.

    lt_cust = CORRESPONDING #( lt_travel DISCARDING DUPLICATES MAPPING customer_id = CustomerId ).

    DELETE lt_cust WHERE customer_id IS INITIAL.

    SELECT FROM /dmo/customer
    FIELDS customer_id
    FOR ALL ENTRIES IN @lt_cust
    WHERE customer_id = @lt_cust-customer_id
    INTO TABLE @DATA(lt_cust_db).

    LOOP AT lt_travel ASSIGNING FIELD-SYMBOL(<ls_travel>).

      IF <ls_travel>-CustomerId IS INITIAL OR
         NOT line_exists( lt_cust_db[ customer_id = <ls_travel>-CustomerId ] ).

        APPEND VALUE #( %tky = <ls_travel>-%tky ) TO failed-yi_travel_eug_m.

        APPEND VALUE #( %tky = <ls_travel>-%tky
                       %msg = NEW /dmo/cm_flight_messages(
                              textid       = /dmo/cm_flight_messages=>customer_unkown
                              customer_id  = <ls_travel>-CustomerId
                              severity     = if_abap_behv_message=>severity-error  )
                       %element-CustomerId = if_abap_behv=>mk-on
           ) TO reported-yi_travel_eug_m.

      ENDIF.
    ENDLOOP.


  ENDMETHOD.

  METHOD validateDates.

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    FIELDS ( BeginDate EndDate )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travels).

    LOOP AT lt_travels INTO DATA(ls_travel).

      IF ls_travel-enddate < ls_travel-BeginDate.

        APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-yi_travel_eug_m.

        APPEND VALUE #( %tky = ls_travel-%tky
                        %msg = NEW /dmo/cm_flight_messages(
                                   textid        = /dmo/cm_flight_messages=>begin_date_bef_end_date
                                   severity      = if_abap_behv_message=>severity-error
                                   travel_id     = ls_travel-TravelId
                                   begin_date    = ls_travel-BeginDate
                                   end_date      = ls_travel-EndDate  )

                        %element-Begindate = if_abap_behv=>mk-on
                        %element-Enddate = if_abap_behv=>mk-on
        ) TO reported-yi_travel_eug_m.


      ELSEIF ls_travel-BeginDate < cl_abap_context_info=>get_system_date( ).

        APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-yi_travel_eug_m.

        APPEND VALUE #( %tky = ls_travel-%tky
                        %msg = NEW /dmo/cm_flight_messages(
                                   textid        = /dmo/cm_flight_messages=>begin_date_on_or_bef_sysdate
                                   severity      = if_abap_behv_message=>severity-error
                                   begin_date    = ls_travel-BeginDate
                                   end_date      = ls_travel-EndDate  )
                        %element-Begindate = if_abap_behv=>mk-on
                        %element-Enddate = if_abap_behv=>mk-on
        ) TO reported-yi_travel_eug_m.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD validateStatus.

    READ ENTITIES OF yi_travel_eug_m IN LOCAL MODE
    ENTITY yi_travel_eug_m
    FIELDS ( OverallStatus )
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_travels).

    LOOP AT lt_travels INTO DATA(ls_travel).

      CASE ls_travel-OverallStatus.
        WHEN 'O' .
        WHEN 'X'.
        WHEN 'A'.
        WHEN OTHERS.
          APPEND VALUE #( %tky = ls_travel-%tky ) TO failed-yi_travel_eug_m.

          APPEND VALUE #( %tky = ls_travel-%tky
                          %msg = NEW /dmo/cm_flight_messages(
                                  textid = /dmo/cm_flight_messages=>status_invalid
                                  severity = if_abap_behv_message=>severity-error
                                  status = ls_travel-OverallStatus
                           )
                           %element-Overallstatus = if_abap_behv=>mk-on
           ) TO reported-yi_travel_eug_m.


      ENDCASE.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
