CLASS zcl_abapgit_gui_celebration DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    "! Remember a successful commit; the next rendered page celebrates it
    CLASS-METHODS commit_done
      IMPORTING
        !ii_repo_online TYPE REF TO zif_abapgit_repo_online
        !iv_files       TYPE i
        !iv_runtime     TYPE i.

    "! Remember a successful pull; the next rendered page celebrates it
    CLASS-METHODS pull_done
      IMPORTING
        !ii_repo    TYPE REF TO zif_abapgit_repo
        !is_checks  TYPE zif_abapgit_definitions=>ty_deserialize_checks
        !iv_runtime TYPE i.

    "! The overlay HTML of a pending celebration, once; empty if there is none
    CLASS-METHODS render
      RETURNING
        VALUE(rv_html) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    CLASS-DATA gv_html TYPE string.

    CLASS-METHODS is_enabled
      RETURNING
        VALUE(rv_enabled) TYPE abap_bool.

    CLASS-METHODS build
      IMPORTING
        !iv_title   TYPE string
        !iv_text    TYPE string
        !iv_count   TYPE i
        !iv_label   TYPE string
        !iv_runtime TYPE i
        !iv_chip    TYPE string OPTIONAL
        !iv_link    TYPE string OPTIONAL
        !iv_link_tx TYPE string OPTIONAL.

    CLASS-METHODS seconds
      IMPORTING
        !iv_runtime       TYPE i
      RETURNING
        VALUE(rv_seconds) TYPE i.

ENDCLASS.



CLASS zcl_abapgit_gui_celebration IMPLEMENTATION.


  METHOD build.

    DATA lv_seconds TYPE i.
    DATA lv_sec_label TYPE string.
    DATA lv_label TYPE string.

    lv_seconds = seconds( iv_runtime ).

    IF lv_seconds = 1.
      lv_sec_label = 'second'.
    ELSE.
      lv_sec_label = 'seconds'.
    ENDIF.

    lv_label = iv_label.
    IF iv_count <> 1.
      lv_label = lv_label && 's'.
    ENDIF.

    gv_html = '<div id="celebration" class="celebration">'
           && '<div class="celebration-card">'
           && '<svg class="celebration-check" viewBox="0 0 100 100">'
           && '<defs><linearGradient id="celebration-grad" x1="0" x2="1">'
           && '<stop offset="0" stop-color="#0070F2"></stop><stop offset="1" stop-color="#00A6E0"></stop>'
           && '</linearGradient></defs>'
           && '<circle cx="50" cy="50" r="45"></circle><path d="M30 52 L45 66 L71 37"></path></svg>'
           && |<h2>{ iv_title }</h2>|
           && |<p>{ iv_text }</p>|
           && '<div class="celebration-stats">'
           && |<div><b data-count="{ iv_count }">{ iv_count }</b>{ lv_label }</div>|
           && |<div><b data-count="{ lv_seconds }">{ lv_seconds }</b>{ lv_sec_label }</div>|
           && '</div>'.

    IF iv_chip IS NOT INITIAL OR iv_link IS NOT INITIAL.
      gv_html = gv_html && '<div class="celebration-actions">'.
      IF iv_chip IS NOT INITIAL.
        gv_html = gv_html && |<code>{ iv_chip }</code>|.
      ENDIF.
      IF iv_link IS NOT INITIAL.
        gv_html = gv_html
          && |<a class="celebration-main" href="sapevent:{ zif_abapgit_definitions=>c_action-url }?url={ iv_link }">|
          && |{ iv_link_tx }</a>|.
      ENDIF.
      gv_html = gv_html && '</div>'.
    ENDIF.

    gv_html = gv_html
           && '<div class="celebration-hint">Click anywhere to close</div>'
           && '</div></div>'.

  ENDMETHOD.


  METHOD commit_done.

    DATA li_repo TYPE REF TO zif_abapgit_repo.
    DATA lo_url TYPE REF TO zcl_abapgit_git_url.
    DATA lv_title TYPE string.
    DATA lv_hash TYPE zif_abapgit_git_definitions=>ty_sha1.
    DATA lv_url TYPE string.
    DATA lv_branch TYPE string.

    IF is_enabled( ) = abap_false.
      RETURN.
    ENDIF.

    li_repo = ii_repo_online.

    IF ii_repo_online->get_url( ) CS 'github.com'.
      lv_title = 'Committed to GitHub'.
    ELSE.
      lv_title = 'Committed and pushed'.
    ENDIF.

    lv_branch = zcl_abapgit_git_branch_utils=>get_display_name( ii_repo_online->get_selected_branch( ) ).

    " The celebration is a bonus: it must never turn a successful commit into an error
    TRY.
        lv_hash = ii_repo_online->get_current_remote( ).
        CREATE OBJECT lo_url.
        lv_url = lo_url->get_commit_display_url( ii_repo_online ).
      CATCH zcx_abapgit_exception.
        CLEAR lv_url.
    ENDTRY.

    build(
      iv_title   = lv_title
      iv_text    = |{ escape( val    = li_repo->get_name( )
                              format = cl_abap_format=>e_html_text ) } &middot; branch {
                      escape( val    = lv_branch
                              format = cl_abap_format=>e_html_text ) }|
      iv_count   = iv_files
      iv_label   = 'file'
      iv_runtime = iv_runtime
      iv_chip    = |{ lv_hash(7) }|
      iv_link    = lv_url
      iv_link_tx = 'View commit' ).

  ENDMETHOD.


  METHOD is_enabled.

    DATA ls_user_settings TYPE zif_abapgit_persist_user=>ty_s_user_settings.

    TRY.
        ls_user_settings = zcl_abapgit_persist_factory=>get_settings( )->read( )->get_user_settings( ).
        rv_enabled = boolc( ls_user_settings-hide_celebration = abap_false ).
      CATCH zcx_abapgit_exception.
        rv_enabled = abap_false.
    ENDTRY.

  ENDMETHOD.


  METHOD pull_done.

    DATA lv_objects TYPE i.

    FIELD-SYMBOLS <ls_overwrite> LIKE LINE OF is_checks-overwrite.

    IF is_enabled( ) = abap_false.
      RETURN.
    ENDIF.

    LOOP AT is_checks-overwrite ASSIGNING <ls_overwrite> WHERE decision = zif_abapgit_definitions=>c_yes.
      lv_objects = lv_objects + 1.
    ENDLOOP.

    build(
      iv_title   = 'Pulled into SAP'
      iv_text    = |{ escape( val    = ii_repo->get_name( )
                              format = cl_abap_format=>e_html_text ) } &middot; package { ii_repo->get_package( ) }|
      iv_count   = lv_objects
      iv_label   = 'object'
      iv_runtime = iv_runtime
      iv_chip    = |{ is_checks-transport-transport }| ).

  ENDMETHOD.


  METHOD render.

    rv_html = gv_html.
    CLEAR gv_html.

  ENDMETHOD.


  METHOD seconds.

    " GET RUN TIME counts microseconds; a celebration never says 0 seconds
    rv_seconds = iv_runtime DIV 1000000.
    IF rv_seconds < 1.
      rv_seconds = 1.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
