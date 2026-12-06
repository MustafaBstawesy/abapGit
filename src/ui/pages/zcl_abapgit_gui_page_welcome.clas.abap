CLASS zcl_abapgit_gui_page_welcome DEFINITION
  PUBLIC
  FINAL
  INHERITING FROM zcl_abapgit_gui_component
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_abapgit_gui_event_handler.
    INTERFACES zif_abapgit_gui_renderable.

    CLASS-METHODS create
      RETURNING
        VALUE(ri_page) TYPE REF TO zif_abapgit_gui_renderable
      RAISING
        zcx_abapgit_exception.

    "! Should the welcome screen open when abapGit starts?
    CLASS-METHODS is_active
      RETURNING
        VALUE(rv_active) TYPE abap_bool
      RAISING
        zcx_abapgit_exception.

  PROTECTED SECTION.

  PRIVATE SECTION.

    CONSTANTS:
      BEGIN OF c_action,
        open_repo TYPE string VALUE 'welcome_open',
        hide      TYPE string VALUE 'welcome_hide',
      END OF c_action.

    CONSTANTS c_max_favorites TYPE i VALUE 6.

    CLASS-METHODS build_main_menu
      RETURNING
        VALUE(ro_menu) TYPE REF TO zcl_abapgit_html_toolbar.

    METHODS render_greeting
      IMPORTING
        !ii_html TYPE REF TO zif_abapgit_html.

    METHODS render_tiles
      IMPORTING
        !ii_html TYPE REF TO zif_abapgit_html
      RAISING
        zcx_abapgit_exception.

    METHODS render_favorites
      IMPORTING
        !ii_html TYPE REF TO zif_abapgit_html
      RAISING
        zcx_abapgit_exception.

    METHODS render_tile
      IMPORTING
        !ii_html  TYPE REF TO zif_abapgit_html
        !iv_icon  TYPE string
        !iv_title TYPE string
        !iv_text  TYPE string
        !iv_act   TYPE string
        !iv_class TYPE string DEFAULT 'welcome-tile'.

    METHODS hide_at_startup
      RAISING
        zcx_abapgit_exception.

ENDCLASS.



CLASS zcl_abapgit_gui_page_welcome IMPLEMENTATION.


  METHOD build_main_menu.

    ro_menu = zcl_abapgit_html_toolbar=>create( 'toolbar-welcome' ).

    ro_menu->add(
      iv_txt = zcl_abapgit_gui_buttons=>repo_list( )
      iv_act = zif_abapgit_definitions=>c_action-abapgit_home
    )->add(
      iv_txt = zcl_abapgit_gui_buttons=>help( )
      io_sub = zcl_abapgit_gui_menus=>help( ) ).

  ENDMETHOD.


  METHOD create.

    DATA lo_component TYPE REF TO zcl_abapgit_gui_page_welcome.

    CREATE OBJECT lo_component.

    ri_page = zcl_abapgit_gui_page_hoc=>create(
      iv_page_title      = 'Welcome'
      io_page_menu       = build_main_menu( )
      ii_child_component = lo_component ).

  ENDMETHOD.


  METHOD hide_at_startup.

    DATA li_persistence TYPE REF TO zif_abapgit_persist_settings.
    DATA lo_settings TYPE REF TO zcl_abapgit_settings.
    DATA ls_user_settings TYPE zif_abapgit_persist_user=>ty_s_user_settings.

    li_persistence = zcl_abapgit_persist_factory=>get_settings( ).
    lo_settings = li_persistence->read( ).
    ls_user_settings = lo_settings->get_user_settings( ).
    ls_user_settings-hide_welcome = abap_true.
    lo_settings->set_user_settings( ls_user_settings ).
    li_persistence->modify( lo_settings ).

    COMMIT WORK AND WAIT.

    MESSAGE 'Welcome screen turned off. Turn it on again in Personal Settings.' TYPE 'S'.

  ENDMETHOD.


  METHOD is_active.

    DATA ls_user_settings TYPE zif_abapgit_persist_user=>ty_s_user_settings.

    ls_user_settings = zcl_abapgit_persist_factory=>get_settings( )->read( )->get_user_settings( ).
    rv_active = boolc( ls_user_settings-hide_welcome = abap_false ).

  ENDMETHOD.


  METHOD render_favorites.

    DATA lt_favorites TYPE zif_abapgit_repo_srv=>ty_repo_list.
    DATA li_repo TYPE REF TO zif_abapgit_repo.
    DATA lv_text TYPE string.

    lt_favorites = zcl_abapgit_repo_srv=>get_instance( )->list_favorites( ).

    IF lt_favorites IS INITIAL.
      RETURN.
    ENDIF.

    ii_html->add( '<div class="welcome-favs">' ).
    ii_html->add( '<h2>Jump back in</h2>' ).
    ii_html->add( '<div class="welcome-fav-list">' ).

    LOOP AT lt_favorites INTO li_repo.
      IF sy-tabix > c_max_favorites.
        EXIT.
      ENDIF.
      lv_text = |{ zcl_abapgit_html=>icon( 'star' ) }|
             && |<span class="wf-name">{ escape( val    = li_repo->get_name( )
                                                  format = cl_abap_format=>e_html_text ) }</span>|
             && |<span class="wf-pkg">{ li_repo->get_package( ) }</span>|.
      ii_html->add_a(
        iv_txt   = lv_text
        iv_act   = |{ c_action-open_repo }?key={ li_repo->get_key( ) }|
        iv_class = 'welcome-fav' ).
    ENDLOOP.

    ii_html->add( '</div>' ).
    ii_html->add( '</div>' ).

  ENDMETHOD.


  METHOD render_greeting.

    " The greeting types itself: every letter is a span with a slightly later start
    DATA lv_name TYPE string.
    DATA lv_rest TYPE string.
    DATA lv_text TYPE string.
    DATA lv_char TYPE string.
    DATA lv_html TYPE string.
    DATA lv_len TYPE i.
    DATA lv_pos TYPE i.
    DATA lv_delay TYPE i.

    lv_name = zcl_abapgit_env_factory=>get_user_record( )->get_name( sy-uname ).
    SPLIT lv_name AT space INTO lv_name lv_rest.

    IF lv_name IS INITIAL.
      lv_text = `Welcome to `.
      lv_name = 'abapGit'.
    ELSE.
      lv_text = `Welcome back, `.
    ENDIF.

    " One single line: whitespace between the letter spans would show as gaps
    lv_html = '<h1 class="welcome-title">'.

    lv_len = strlen( lv_text ).
    DO lv_len TIMES.
      lv_pos = sy-index - 1.
      lv_char = substring( val = lv_text
                           off = lv_pos
                           len = 1 ).
      lv_delay = 150 + lv_pos * 40.
      lv_html = lv_html && |<span class="wl" style="animation-delay: { lv_delay }ms">{ lv_char }</span>|.
    ENDDO.

    lv_delay = 150 + lv_len * 40.
    lv_html = lv_html
           && |<span class="welcome-name" style="animation-delay: { lv_delay }ms, { lv_delay }ms">|
           && |{ escape( val    = lv_name
                         format = cl_abap_format=>e_html_text ) }</span></h1>|.

    ii_html->add( lv_html ).

  ENDMETHOD.


  METHOD render_tile.

    ii_html->add_a(
      iv_txt   = |<span class="wt-icon">{ zcl_abapgit_html=>icon( iv_icon ) }</span>|
              && |<span class="wt-title">{ iv_title }</span>|
              && |<span class="wt-text">{ iv_text }</span>|
      iv_act   = iv_act
      iv_class = iv_class ).

  ENDMETHOD.


  METHOD render_tiles.

    DATA lv_count TYPE i.
    DATA lv_repos TYPE string.

    lv_count = lines( zcl_abapgit_repo_srv=>get_instance( )->list( ) ).

    CASE lv_count.
      WHEN 0.
        lv_repos = 'No repositories yet'.
      WHEN 1.
        lv_repos = '1 repository'.
      WHEN OTHERS.
        lv_repos = |{ lv_count } repositories|.
    ENDCASE.

    ii_html->add( '<div class="welcome-tiles">' ).

    render_tile(
      ii_html  = ii_html
      iv_icon  = 'bars'
      iv_title = 'Repository List'
      iv_text  = lv_repos
      iv_act   = zif_abapgit_definitions=>c_action-abapgit_home
      iv_class = 'welcome-tile main' ).

    render_tile(
      ii_html  = ii_html
      iv_icon  = 'cloud-upload-alt'
      iv_title = 'Add a Repository'
      iv_text  = 'Clone from GitHub or any git server'
      iv_act   = zif_abapgit_definitions=>c_action-repo_newonline ).

    render_tile(
      ii_html  = ii_html
      iv_icon  = 'circle-play-regular'
      iv_title = 'Quick Guide'
      iv_text  = 'abapGit in 5 short steps'
      iv_act   = zif_abapgit_definitions=>c_action-go_guide ).

    ii_html->add( '</div>' ).

  ENDMETHOD.


  METHOD zif_abapgit_gui_event_handler~on_event.

    DATA lv_key TYPE zif_abapgit_persistence=>ty_repo-key.

    CASE ii_event->mv_action.
      WHEN c_action-open_repo.
        lv_key = ii_event->query( )->get( 'KEY' ).
        zcl_abapgit_persist_factory=>get_user( )->set_repo_show( lv_key ).
        rs_handled-page  = zcl_abapgit_gui_page_repo_view=>create( lv_key ).
        rs_handled-state = zcl_abapgit_gui=>c_event_state-new_page_replacing.

      WHEN c_action-hide.
        hide_at_startup( ).
        rs_handled-page  = zcl_abapgit_gui_page_repo_over=>create( ).
        rs_handled-state = zcl_abapgit_gui=>c_event_state-new_page_replacing.

    ENDCASE.

  ENDMETHOD.


  METHOD zif_abapgit_gui_renderable~render.

    register_handlers( ).

    CREATE OBJECT ri_html TYPE zcl_abapgit_html.

    ri_html->add( '<div class="welcome">' ).

    ri_html->add( '<div class="welcome-hero">' ).
    ri_html->add( |<div class="welcome-kicker">abapGit { zif_abapgit_version=>c_abap_version }</div>| ).
    render_greeting( ri_html ).
    ri_html->add( '<p class="welcome-sub">Git for your ABAP code. Where do you want to start?</p>' ).
    ri_html->add( '</div>' ).

    render_tiles( ri_html ).

    render_favorites( ri_html ).

    ri_html->add( '<div class="welcome-foot">' ).
    ri_html->add_a(
      iv_txt   = |Don't show this at startup|
      iv_act   = c_action-hide
      iv_class = 'welcome-hide' ).
    ri_html->add( '<span>You can turn it on again in Personal Settings.</span>' ).
    ri_html->add( '</div>' ).

    ri_html->add( '</div>' ).

  ENDMETHOD.
ENDCLASS.
