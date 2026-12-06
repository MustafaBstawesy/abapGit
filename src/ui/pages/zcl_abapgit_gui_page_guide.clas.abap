CLASS zcl_abapgit_gui_page_guide DEFINITION
  PUBLIC
  FINAL
  INHERITING FROM zcl_abapgit_gui_component
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zif_abapgit_gui_renderable.

    CLASS-METHODS create
      RETURNING
        VALUE(ri_page) TYPE REF TO zif_abapgit_gui_renderable
      RAISING
        zcx_abapgit_exception.

  PROTECTED SECTION.

  PRIVATE SECTION.

    CLASS-METHODS build_main_menu
      RETURNING
        VALUE(ro_menu) TYPE REF TO zcl_abapgit_html_toolbar.

    METHODS render_step
      IMPORTING
        !ii_html   TYPE REF TO zif_abapgit_html
        !iv_number TYPE i
        !iv_title  TYPE string
        !iv_text   TYPE string
        !iv_hint   TYPE string OPTIONAL
        !iv_screen TYPE string.

    METHODS render_footer
      IMPORTING
        !ii_html TYPE REF TO zif_abapgit_html.

ENDCLASS.



CLASS zcl_abapgit_gui_page_guide IMPLEMENTATION.


  METHOD build_main_menu.

    ro_menu = zcl_abapgit_html_toolbar=>create( 'toolbar-guide' ).

    ro_menu->add(
      iv_txt = zcl_abapgit_gui_buttons=>repo_list( )
      iv_act = zif_abapgit_definitions=>c_action-abapgit_home
    )->add(
      iv_txt = zcl_abapgit_gui_buttons=>new_online( )
      iv_act = zif_abapgit_definitions=>c_action-repo_newonline
    )->add(
      iv_txt = zcl_abapgit_gui_buttons=>new_offline( )
      iv_act = zif_abapgit_definitions=>c_action-repo_newoffline
    )->add(
      iv_txt = zcl_abapgit_gui_buttons=>help( )
      io_sub = zcl_abapgit_gui_menus=>help( ) ).

  ENDMETHOD.


  METHOD create.

    DATA lo_component TYPE REF TO zcl_abapgit_gui_page_guide.

    CREATE OBJECT lo_component.

    ri_page = zcl_abapgit_gui_page_hoc=>create(
      iv_page_title      = 'Quick Guide'
      io_page_menu       = build_main_menu( )
      ii_child_component = lo_component ).

  ENDMETHOD.


  METHOD render_footer.

    ii_html->add( '<div class="guide-footer">' ).
    ii_html->add( '<span class="guide-tip">Tip: press <kbd>?</kbd> for all shortcuts' ).
    ii_html->add( ' and <kbd>F1</kbd> to search any command.</span>' ).
    ii_html->add_a(
      iv_txt   = 'Repository List'
      iv_act   = zif_abapgit_definitions=>c_action-abapgit_home
      iv_class = 'guide-cta' ).
    ii_html->add_a(
      iv_txt   = zcl_abapgit_gui_buttons=>new_online( )
      iv_act   = zif_abapgit_definitions=>c_action-repo_newonline
      iv_class = 'guide-cta main' ).
    ii_html->add( '</div>' ).

  ENDMETHOD.


  METHOD render_step.

    ii_html->add( '<li class="guide-step">' ).
    ii_html->add( |<div class="guide-num">{ iv_number }</div>| ).
    ii_html->add( '<div class="guide-text">' ).
    ii_html->add( |<h2>{ iv_title }</h2>| ).
    ii_html->add( |<p>{ iv_text }</p>| ).
    IF iv_hint IS NOT INITIAL.
      ii_html->add( |<p class="guide-hint">{ iv_hint }</p>| ).
    ENDIF.
    ii_html->add( '</div>' ).
    ii_html->add( '<div class="guide-screen">' ).
    ii_html->add( '<div class="gs-bar"><i></i><i></i><i></i></div>' ).
    ii_html->add( |<div class="gs-body">{ iv_screen }</div>| ).
    ii_html->add( '</div>' ).
    ii_html->add( '</li>' ).

  ENDMETHOD.


  METHOD zif_abapgit_gui_renderable~render.

    CREATE OBJECT ri_html TYPE zcl_abapgit_html.

    ri_html->add( '<div class="guide">' ).

    ri_html->add( '<div class="guide-hero">' ).
    ri_html->add( '<div class="guide-kicker">Quick Guide</div>' ).
    ri_html->add( '<h1>abapGit in 5 steps</h1>' ).
    ri_html->add( '<p>From a git repository to your SAP system and back.</p>' ).
    ri_html->add( '</div>' ).

    ri_html->add( '<ol class="guide-steps">' ).

    render_step(
      ii_html   = ri_html
      iv_number = 1
      iv_title  = 'Add your repository'
      iv_text   = 'Click <b>New Online</b>, paste the git URL and pick a package.'
      iv_hint   = 'No git server? <b>New Offline</b> works with ZIP files.'
      iv_screen = '<div class="gs-row"><span class="gs-btn">Flow</span>'
               && '<span class="gs-btn gs-hot">New Online</span><span class="gs-btn">New Offline</span></div>'
               && '<div class="gs-row"><span class="gs-line gs-w70"></span></div>'
               && '<div class="gs-row"><span class="gs-line gs-w50"></span></div>' ).

    render_step(
      ii_html   = ri_html
      iv_number = 2
      iv_title  = 'Pull the code'
      iv_text   = 'Open the repository and click <b>Pull</b>. The objects are created in SAP.'
      iv_screen = '<div class="gs-row"><span class="gs-line gs-w30"></span></div>'
               && '<div class="gs-row gs-right"><span class="gs-btn gs-hot">Pull</span>'
               && '<span class="gs-btn">Stage</span><span class="gs-btn">Diff</span></div>'
               && '<div class="gs-row"><span class="gs-line gs-fill"></span></div>' ).

    render_step(
      ii_html   = ri_html
      iv_number = 3
      iv_title  = 'Change your code'
      iv_text   = 'Edit objects as usual in SE80 or ADT. Changed objects get an <b>M</b> badge.'
      iv_screen = '<div class="gs-row"><span class="gs-tag">CLAS</span><span class="gs-line gs-fill"></span>'
               && '<span class="gs-tag gs-hot">M</span></div>'
               && '<div class="gs-row"><span class="gs-tag">PROG</span><span class="gs-line gs-fill"></span></div>'
               && '<div class="gs-row"><span class="gs-tag">TABL</span><span class="gs-line gs-fill"></span></div>' ).

    render_step(
      ii_html   = ri_html
      iv_number = 4
      iv_title  = 'Stage your changes'
      iv_text   = 'Click <b>Stage</b> and press <b>add</b> on the files you want to save.'
      iv_screen = '<div class="gs-row"><span class="gs-line gs-w30"></span></div>'
               && '<div class="gs-row"><span class="gs-tag">CLAS</span><span class="gs-line gs-fill"></span>'
               && '<span class="gs-btn gs-hot">add</span></div>'
               && '<div class="gs-row"><span class="gs-tag">PROG</span><span class="gs-line gs-fill"></span>'
               && '<span class="gs-btn">add</span></div>' ).

    render_step(
      ii_html   = ri_html
      iv_number = 5
      iv_title  = 'Commit'
      iv_text   = 'Write a short message and click <b>Commit</b>. Your change is now in git.'
      iv_screen = '<div class="gs-row"><span class="gs-line gs-w30"></span></div>'
               && '<div class="gs-row"><span class="gs-box gs-fill"></span></div>'
               && '<div class="gs-row gs-right"><span class="gs-btn gs-hot">Commit</span></div>' ).

    ri_html->add( '</ol>' ).

    render_footer( ri_html ).

    ri_html->add( '</div>' ).

  ENDMETHOD.
ENDCLASS.
