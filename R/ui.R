library(shiny)
library(leaflet)
library(DT)
library(bslib)

# ============================================================================
# PARTIE 1 — THÈME
# ============================================================================
app_theme <- bs_theme(
  version      = 5,
  bg           = "#FAF8F4",
  fg           = "#123430",
  primary      = "#0F766E",
  secondary    = "#78716C",
  success      = "#4F9A2B",
  warning      = "#D97706",
  base_font    = font_google("Public Sans", local = TRUE),
  heading_font = font_google("Public Sans", local = TRUE),
  "border-radius"     = "0.6rem",
  "border-color"      = "#E7E2D8",
  "card-border-color" = "#E7E2D8"
)

# ============================================================================
# PARTIE 2 — STYLE (intégré dans ce fichier)
# ============================================================================
app_css <- r"---(
:root {
  --bg:#FAF8F4; --surface:#fff; --primary:#0F766E; --primary-soft:#E6F4F1;
  --navy:#123430; --muted:#78716C; --success:#4F9A2B; --warning:#D97706;
  --border:#E7E2D8; --r:10px; --shadow:0 1px 2px rgba(18,52,48,.05), 0 3px 10px rgba(18,52,48,.03);
}
body { background:var(--bg); color:var(--navy); font-size:.94rem; }

/* ---------- Sidebar ---------- */
.bslib-sidebar-layout { --bslib-sidebar-bg: var(--surface); }
.bslib-sidebar-layout > .sidebar { background:var(--surface) !important; border-right:1px solid var(--border) !important; }
.bslib-sidebar-layout > .collapse-toggle { display:none !important; }
.app-sidebar .sidebar-content { padding:1.3rem 1rem !important; height:100%; display:flex; flex-direction:column; }
.brand { display:flex; align-items:center; gap:.7rem; padding:0 .5rem 1.2rem; margin-bottom:1.1rem; border-bottom:1px solid var(--border); }
.brand-logo { width:36px; height:36px; border-radius:9px; background:var(--primary); display:flex; align-items:center; justify-content:center; flex-shrink:0; }
.brand-name { font-weight:600; font-size:.93rem; line-height:1.2; }
.brand-sub { font-size:.7rem; color:var(--muted); margin-top:2px; line-height:1.25; }
.nav-label { font-size:.68rem; letter-spacing:.07em; font-weight:600; color:var(--muted); padding:0 .75rem .45rem; }
#main_tabs { flex-direction:column; gap:3px; }
#main_tabs .nav-item { width:100%; }
#main_tabs .nav-link { display:flex; align-items:center; width:100%; padding:.55rem .75rem; border-radius:8px; color:var(--muted); font-weight:500; font-size:.9rem; }
#main_tabs .nav-link:hover { background:#F1EDE6; color:var(--navy); }
#main_tabs .nav-link.active { background:var(--primary-soft); color:var(--primary); font-weight:600; }
#main_tabs .nav-ico { width:20px; margin-right:.7rem; text-align:center; font-size:.9rem; }
.nav-item-inner { display:flex; align-items:center; }
#main_tabs ~ .tab-content, .sidebar .tab-content { display:none; }
.sidebar-footer { margin-top:auto; padding:.8rem .75rem 0; border-top:1px solid var(--border); color:var(--muted); font-size:.76rem; display:flex; align-items:center; gap:.5rem; }

/* ---------- En-tête ---------- */
.main-wrap { max-width:1360px; margin:0 auto; padding:.4rem .5rem 2.5rem; }
.app-header { display:flex; justify-content:space-between; align-items:flex-start; gap:1rem; padding:.4rem 0 1.4rem; flex-wrap:wrap; }
.app-header h1 { font-size:1.6rem; font-weight:600; letter-spacing:-.015em; margin:0; }
.app-header p { margin:.3rem 0 0; color:var(--muted); }
.status-pill { display:inline-flex; align-items:center; gap:.45rem; border:1px solid var(--border); background:var(--surface); border-radius:999px; padding:.3rem .75rem; font-size:.78rem; color:var(--muted); }
.status-dot { width:7px; height:7px; border-radius:50%; background:var(--success); }

/* ---------- Cartes ---------- */
.sx-card, .card { background:var(--surface); border:1px solid var(--border); border-radius:var(--r); box-shadow:var(--shadow); margin-bottom:1rem; }
.sx-card-header, .card-header { background:transparent; border-bottom:1px solid var(--border); font-weight:600; font-size:.92rem; padding:.85rem 1.2rem; display:flex; align-items:center; gap:.55rem; }
.hdr-ico { color:var(--primary); font-size:.9rem; }
.card-body { padding:1.2rem; }
.hint { color:var(--muted); font-size:.83rem; margin:.3rem 0 0; }
.section-title { font-size:1rem; font-weight:600; margin:1.7rem 0 .8rem; }

/* ---------- Accueil : intro ---------- */
.hero { display:flex; align-items:center; justify-content:space-between; gap:2rem; background-color:var(--navy);
  background-image:radial-gradient(rgba(153,246,228,.12) 1px, transparent 1px); background-size:18px 18px;
  color:#fff; border-radius:12px; padding:1.9rem 2.1rem; margin-bottom:1.1rem; overflow:hidden; }
.hero-art { flex:0 0 330px; max-width:330px; }
.hero-art svg { width:100%; height:auto; display:block; }
@media (max-width:992px) { .hero-art { display:none; } }
.hero h2 { font-size:1.45rem; font-weight:600; letter-spacing:-.015em; line-height:1.3; margin:0 0 .7rem; color:#fff; max-width:680px; }
.hero p { color:#C7DAD6; line-height:1.65; margin:0 0 .6rem; max-width:720px; }
.hero p:last-child { margin-bottom:0; }
@media (max-width:768px) { .hero { padding:1.4rem; } }

/* ---------- KPI (statiques + résultats serveur) ---------- */
.stat-strip { display:grid; grid-template-columns:repeat(auto-fit, minmax(220px, 1fr)); gap:.9rem; margin-bottom:.3rem; }
.stat-strip > .shiny-html-output:empty { display:none; }
.kpi-card { display:flex; align-items:center; gap:.95rem; background:var(--surface); border:1px solid var(--border); border-radius:var(--r); box-shadow:var(--shadow); padding:1rem 1.15rem; height:100%; }
.kpi-icon { width:42px; height:42px; border-radius:10px; display:flex; align-items:center; justify-content:center; font-size:1.05rem; flex-shrink:0; }
.kpi-title { font-size:.78rem; color:var(--muted); font-weight:500; }
.kpi-value { font-size:1.55rem; font-weight:600; line-height:1.2; font-variant-numeric:tabular-nums; }
.kpi-note { font-size:.74rem; color:var(--muted); margin-top:1px; }
.accent-blue   .kpi-icon, .accent-blue   .method-icon { background:#E6F4F1; color:var(--primary); }
.accent-green  .kpi-icon, .accent-green  .method-icon { background:#EEF5E6; color:var(--success); }
.accent-orange .kpi-icon, .accent-orange .method-icon { background:#FEF3E2; color:var(--warning); }

/* ---------- Cartes de méthodes ---------- */
.method-card { background:var(--surface); border:1px solid var(--border); border-radius:var(--r); box-shadow:var(--shadow); padding:1.3rem; height:100%; }
.method-head { display:flex; align-items:center; gap:.8rem; margin-bottom:.75rem; }
.method-icon { width:38px; height:38px; border-radius:9px; display:flex; align-items:center; justify-content:center; flex-shrink:0; }
.method-head h5 { font-size:.97rem; font-weight:600; margin:0; line-height:1.3; }
.method-card p { color:var(--muted); line-height:1.6; margin:0; }

/* ---------- Formulaires ---------- */
.form-label, .control-label { font-weight:500; font-size:.85rem; }
.form-select, .form-control, .selectize-input { border:1px solid var(--border) !important; border-radius:8px !important; box-shadow:none !important; padding:.5rem .75rem; }
.form-select:focus, .form-control:focus, .selectize-input.focus { border-color:var(--primary) !important; box-shadow:0 0 0 2px rgba(15,118,110,.18) !important; }
.params-box { background:#FAF8F4; border:1px solid var(--border); border-radius:8px; padding:.9rem 1rem; margin-top:.4rem; }
.params-title { font-size:.7rem; letter-spacing:.06em; text-transform:uppercase; font-weight:600; color:var(--muted); margin-bottom:.55rem; }
.info-box { line-height:1.7; }
.info-card .card-body { color:var(--muted); line-height:1.65; }
.well { background:#FAF8F4; border:1px solid var(--border); border-radius:8px; box-shadow:none; padding:.9rem 1rem; margin:0; color:var(--navy); line-height:1.65; }
.well p { margin:0; }

/* ---------- Boutons ---------- */
.btn-primary, .btn-run { background:var(--primary); border-color:var(--primary); border-radius:8px; font-weight:500; padding:.6rem 1.2rem; box-shadow:none; }
.btn-primary:hover, .btn-run:hover { background:#0B5F58; border-color:#0B5F58; }
.btn-run i, .btn-run svg { margin-right:.45rem; }
.btn-export { background:var(--surface); color:var(--navy); border:1px solid var(--border); border-radius:8px; font-weight:500; padding:.55rem 1.1rem; }
.btn-export:hover { border-color:var(--primary); color:var(--primary); background:var(--primary-soft); }
.export-row { display:flex; justify-content:flex-end; }
.compare-intro { display:flex; justify-content:space-between; align-items:center; gap:1rem; flex-wrap:wrap; margin-bottom:1rem; }
.compare-intro p { margin:0; color:var(--muted); max-width:660px; }

/* ---------- Légende & cartes ---------- */
.legend-bar { display:flex; gap:1.4rem; background:transparent; border-top:1px solid var(--border); padding:.65rem 1.2rem; font-size:.82rem; color:var(--muted); }
.legend-item { display:inline-flex; align-items:center; gap:.45rem; }
.legend-dot { width:10px; height:10px; border-radius:50%; display:inline-block; }
.legend-dot.depot { background:#DC2626; } .legend-dot.client { background:#0F766E; }
.leaflet-container { border-radius:0 0 var(--r) var(--r); background-color:#FDFCF9; font-family:inherit;
  background-image:linear-gradient(#EEE9DF 1px, transparent 1px), linear-gradient(90deg, #EEE9DF 1px, transparent 1px); background-size:36px 36px; }
.leaflet-control-zoom a { color:var(--navy) !important; }
.shiny-output-error-validation { color:var(--muted); text-align:center; padding:3.2rem 1rem; font-size:.92rem; }

/* ---------- Parcours + complexité ---------- */
.steps { display:grid; grid-template-columns:repeat(auto-fit, minmax(210px, 1fr)); gap:.9rem; }
.step { background:var(--surface); border:1px solid var(--border); border-radius:var(--r); padding:1rem 1.1rem; box-shadow:var(--shadow); }
.step-num { width:24px; height:24px; border-radius:50%; background:var(--primary-soft); color:var(--primary); font-size:.76rem; font-weight:600; display:inline-flex; align-items:center; justify-content:center; margin-bottom:.55rem; }
.step h6 { font-size:.9rem; font-weight:600; margin:0 0 .2rem; }
.step p { font-size:.83rem; color:var(--muted); margin:0; line-height:1.5; }
.method-card { display:flex; flex-direction:column; }
.method-foot { margin-top:auto; padding-top:.85rem; border-top:1px solid var(--border); display:flex; justify-content:space-between; align-items:baseline; font-size:.78rem; color:var(--muted); }
.method-card p { margin-bottom:1rem; }
.method-foot code { color:var(--navy); background:#F1EDE6; padding:.1rem .4rem; border-radius:5px; font-size:.78rem; }
#tab_content > * { animation:rise .22s ease-out; }
@keyframes rise { from { opacity:0; transform:translateY(5px); } to { opacity:1; transform:none; } }

/* ---------- Tableaux ---------- */
.table { --bs-table-bg:transparent; font-size:.89rem; margin-bottom:0; }
.table th { color:var(--muted); font-weight:600; font-size:.72rem; text-transform:uppercase; letter-spacing:.05em; border-bottom:1px solid var(--border); }
.table td { border-color:var(--border); vertical-align:middle; }
table.dataTable thead th { border-bottom:1px solid var(--border) !important; color:var(--muted); font-size:.72rem; text-transform:uppercase; letter-spacing:.05em; }
table.dataTable tbody tr:hover { background:#FAF8F4 !important; }
.dataTables_wrapper .paginate_button.current { background:var(--primary-soft) !important; border:1px solid var(--primary) !important; color:var(--primary) !important; border-radius:6px; }
)---"

# ============================================================================
# PARTIE 3 — HELPERS
# ============================================================================
logo_svg <- HTML('
<svg viewBox="0 0 32 32" width="20" height="20" fill="none" stroke="#fff"
     stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="7" cy="25" r="3"/><circle cx="25" cy="7" r="3"/>
  <path d="M10 25h9a5 5 0 0 0 0-10h-6a5 5 0 0 1 0-10h9"/>
</svg>')

route_svg <- HTML('
<svg viewBox="0 0 360 200" fill="none" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  <path d="M40 150 L85 80 L135 35 L150 105 L215 60 L265 28 L325 75 L300 150 L220 165 L125 160 Z"
        stroke="#2DD4BF" stroke-width="2.2" opacity=".95"/>
  <g fill="#99F6E4">
    <circle cx="85" cy="80" r="4.5"/><circle cx="135" cy="35" r="4.5"/><circle cx="150" cy="105" r="4.5"/>
    <circle cx="215" cy="60" r="4.5"/><circle cx="265" cy="28" r="4.5"/><circle cx="325" cy="75" r="4.5"/>
    <circle cx="300" cy="150" r="4.5"/><circle cx="220" cy="165" r="4.5"/><circle cx="125" cy="160" r="4.5"/>
  </g>
  <circle cx="40" cy="150" r="9" fill="#F87171" stroke="#fff" stroke-width="2"/>
  <text x="40" y="180" fill="#C7DAD6" font-size="11" text-anchor="middle" font-family="sans-serif">dépôt</text>
</svg>')

nav_item <- function(label, icon_name, value) {
  nav_panel(
    title = tags$span(class = "nav-item-inner",
                      icon(icon_name, class = "nav-ico"), label),
    value = value
  )
}

# Carte KPI (utilisée par accueil_ui et par server.R pour les résultats)
# tone : "success" | "warning" | "primary"  (ou accent : "green" | "orange" | "blue")
stat_block <- function(label, value, note = NULL, tone = NULL,
                       icon_name = "circle", accent = NULL) {
  if (is.null(accent)) {
    accent <- switch(if (is.null(tone)) "primary" else tone,
                     success = "green", warning = "orange", "blue")
  }
  div(class = paste("kpi-card", paste0("accent-", accent)),
      div(class = "kpi-icon", icon(icon_name)),
      div(class = "kpi-body",
          div(class = "kpi-title", label),
          div(class = "kpi-value", value),
          if (!is.null(note)) div(class = "kpi-note", note)))
}

method_card <- function(title, text, icon_name, accent, foot_label = NULL, foot_value = NULL) {
  div(class = paste("method-card", paste0("accent-", accent)),
      div(class = "method-head",
          div(class = "method-icon", icon(icon_name)),
          h5(title)),
      p(text),
      if (!is.null(foot_label))
        div(class = "method-foot", span(foot_label), tags$code(foot_value)))
}

step_card <- function(num, title, text) {
  div(class = "step", div(class = "step-num", num), h6(title), p(text))
}

section_card <- function(title, ..., icon_name = NULL, class = NULL) {
  card(class = paste("sx-card", class),
       card_header(class = "sx-card-header",
                   if (!is.null(icon_name)) icon(icon_name, class = "hdr-ico"),
                   span(title)),
       ...)
}

# ============================================================================
# PARTIE 4 — INTERFACE PRINCIPALE
# ============================================================================
ui <- page_sidebar(
  title        = NULL,
  window_title = "Delivery Optimization",
  theme        = app_theme,
  fillable     = FALSE,
  
  tags$head(
    tags$style(HTML(app_css)),
    tags$script(HTML("
      const PAGE_META = {
        accueil:    ['Accueil',    'Le problème, et les trois approches comparées dans ce projet.'],
        donnees:    ['Données',    'Choisissez une instance TSPLIB et visualisez la position des points.'],
        simulation: ['Simulation', 'Choisissez un algorithme, réglez ses paramètres et lancez l\\u2019exécution.'],
        resultats:  ['Résultats',  'Itinéraire obtenu, distance, temps de calcul et statut d\\u2019optimalité.'],
        comparaison:['Comparaison','Les trois algorithmes sur la même instance, côte à côte.']
      };
      $(document).on('shiny:inputchanged', function(e) {
        if (e.name === 'main_tabs' && PAGE_META[e.value]) {
          $('#page-title').text(PAGE_META[e.value][0]);
          $('#page-desc').text(PAGE_META[e.value][1]);
        }
      });
    "))
  ),
  
  sidebar = sidebar(
    id = "sidebar_main", width = 260, open = "always", class = "app-sidebar",
    
    div(class = "brand",
        div(class = "brand-logo", logo_svg),
        div(div(class = "brand-name", "Delivery Optimization"),
            div(class = "brand-sub", "TSP & Combinatorial Optimization"))),
    
    div(class = "nav-label", "NAVIGATION"),
    
    navset_pill(
      id = "main_tabs",
      nav_item("Accueil",     "house",        "accueil"),
      nav_item("Données",     "database",     "donnees"),
      nav_item("Simulation",  "sliders",      "simulation"),
      nav_item("Résultats",   "chart-line",   "resultats"),
      nav_item("Comparaison", "code-compare", "comparaison")
    ),
    
    div(class = "sidebar-footer", icon("graduation-cap"), span("Academic Project"))
  ),
  
  div(class = "main-wrap",
      div(class = "app-header",
          div(h1(id = "page-title", "Accueil"),
              p(id = "page-desc",
                "Le problème, et les trois approches comparées dans ce projet.")),
          div(class = "status-pill", span(class = "status-dot"), "Prêt")),
      
      uiOutput("tab_content")
  )
)

# ============================================================================
# PARTIE 5 — ACCUEIL  (accueil_ui)
# ============================================================================
accueil_ui <- tagList(
  div(class = "hero",
      div(class = "hero-text",
          h2("Dans quel ordre visiter les clients pour parcourir le moins de distance ?"),
          p("Un livreur part du dépôt, passe chez chaque client une seule fois puis revient : ",
            "c'est le problème du voyageur de commerce (TSP)."),
          p("Dès 51 points, il existe plus de 10", tags$sup("64"),
            " tournées possibles. Ce projet compare une méthode exacte, une heuristique ",
            "et une métaheuristique sur deux instances de référence.")),
      div(class = "hero-art", route_svg)),
  
  div(class = "stat-strip",
      stat_block("Jeux de données", "6", "EIL51 · PR226 · NRW1379 · ...", icon_name = "database", accent = "blue"),
      stat_block("Algorithmes", "3", "Exact · heuristique · métaheuristique", icon_name = "gears", accent = "green"),
      stat_block("Approches d'optimisation", "3", "Optimalité contre rapidité", icon_name = "bullseye", accent = "orange")),
  
  h4(class = "section-title", "Les trois approches"),
  
  layout_columns(
    col_widths = breakpoints(sm = 12, lg = 4),
    method_card("Méthode exacte : Branch & Bound",
                "Garantit la solution optimale en explorant intelligemment l'espace des solutions. Limité par le temps sur les grands jeux de données.",
                "sitemap", "blue", "Complexité", "exponentielle (pire cas)"),
    method_card("Heuristique : Glouton",
                "Méthode rapide qui choisit toujours le client le plus proche. Ne garantit pas l'optimalité mais est instantané.",
                "bolt", "green", "Complexité", "O(n²)"),
    method_card("Métaheuristique : Génétique",
                "Inspiré de l'évolution naturelle. Utilise la sélection, le croisement et la mutation pour converger vers de très bonnes solutions.",
                "dna", "orange", "Complexité", "O(g · p · n)")
  ),
  
  h4(class = "section-title", "Parcours conseillé"),
  
  div(class = "steps",
      step_card("1", "Données", "Choisir l'instance EIL51 ou PR226 et voir les points."),
      step_card("2", "Simulation", "Régler un algorithme et lancer l'exécution."),
      step_card("3", "Résultats", "Lire l'itinéraire, la distance et le statut."),
      step_card("4", "Comparaison", "Confronter les trois algorithmes d'un coup."))
)

# ============================================================================
# PARTIE 6 — DONNÉES  (donnees_ui)
# ============================================================================
donnees_ui <- tagList(
  layout_columns(
    col_widths = breakpoints(sm = 12, lg = c(5, 7)),
    section_card(
      "Jeu de données", icon_name = "database",
      selectInput("dataset_choice", "Choisir un dataset :",
                  choices = c("EIL51 - 51 points" = "datasets/eil51.tsp",
                              "PR226 - 226 points" = "datasets/pr226.tsp",
                              "BERLIN52 - 52 points" = "datasets/berlin52.tsp",
                              "EIL76 - 76 points" = "datasets/eil76.tsp",
                              "CH130 - 130 points" = "datasets/ch130.tsp",
                              "NRW1379 - 1379 points" = "datasets/nrw1379.tsp"),
                  width = "100%"),
      p(class = "hint", "Utilisé par la simulation et la comparaison.")
    ),
    section_card(
      "Informations", icon_name = "circle-info",
      div(class = "info-box", uiOutput("dataset_info"))
    )
  ),
  section_card(
    "Position des points", icon_name = "map-location-dot",
    leafletOutput("points_map", height = "560px"),
    card_footer(
      class = "legend-bar",
      span(class = "legend-item", span(class = "legend-dot depot"), "Dépôt"),
      span(class = "legend-item", span(class = "legend-dot client"), "Clients")
    )
  )
)

# ============================================================================
# PARTIE 7 — SIMULATION  (simulation_ui)
# ============================================================================
simulation_ui <- layout_columns(
  col_widths = breakpoints(sm = 12, lg = c(7, 5)),
  section_card(
    "Configuration", icon_name = "sliders",
    selectInput("algo_choice", "Choisir un algorithme :",
                choices = c("Branch and Bound" = "branch_bound",
                            "Glouton (Plus Proche Voisin)" = "greedy",
                            "Algorithme Génétique" = "genetic"),
                width = "100%"),
    div(class = "params-box",
        div(class = "params-title", "Paramètres"),
        uiOutput("algo_params")),
    actionButton("run_algo",
                 label = tagList(icon("play"), "Lancer l'exécution"),
                 class = "btn-primary btn-run mt-3")
  ),
  section_card(
    "À propos de l'algorithme", icon_name = "circle-info", class = "info-card",
    uiOutput("algo_description")
  )
)

# ============================================================================
# PARTIE 8 — RÉSULTATS  (resultats_ui)
# ============================================================================
resultats_ui <- tagList(
  div(class = "stat-strip",
      uiOutput("kpi_distance"),
      uiOutput("kpi_time"),
      uiOutput("kpi_points"),
      uiOutput("kpi_status")),
  section_card(
    "Itinéraire trouvé", icon_name = "route",
    leafletOutput("route_map", height = "560px")
  ),
  section_card(
    "Détails de l'exécution", icon_name = "list-check",
    tableOutput("result_details"),
    uiOutput("ga_history_plot")
  )
)

# ============================================================================
# PARTIE 9 — COMPARAISON  (comparaison_ui)
# ============================================================================
comparaison_ui <- tagList(
  section_card(
    "Comparaison globale", icon_name = "code-compare",
    div(style = "display: flex; align-items: center; gap: 1rem; flex-wrap: wrap; margin-bottom: 1rem; background: var(--bg); padding: 0.75rem 1rem; border-radius: 8px; border: 1px solid var(--border);",
        div(style = "flex: 0 0 260px; margin-bottom: 0;",
            selectInput("comp_dataset_choice", NULL,
                        choices = c("EIL51 - 51 points" = "datasets/eil51.tsp",
                                    "PR226 - 226 points" = "datasets/pr226.tsp",
                                    "BERLIN52 - 52 points" = "datasets/berlin52.tsp",
                                    "EIL76 - 76 points" = "datasets/eil76.tsp",
                                    "CH130 - 130 points" = "datasets/ch130.tsp",
                                    "NRW1379 - 1379 points" = "datasets/nrw1379.tsp"),
                        width = "100%", selectize = FALSE)),
        div(style = "flex: 1; color: var(--muted); font-size: 0.85rem;",
            "Compare Branch & Bound, Glouton et Génétique sur le dataset sélectionné."),
        div(style = "flex: 0 0 auto;",
            actionButton("run_all",
                         label = tagList(icon("play"), "Lancer"),
                         class = "btn-primary btn-run", style = "padding: 0.4rem 1rem;"))
    ),
    DTOutput("comparison_table")
  ),
  layout_columns(
    col_widths = breakpoints(sm = 12, lg = c(6, 6)),
    section_card("Distance totale",    icon_name = "ruler",     plotOutput("dist_comp_plot", height = "280px")),
    section_card("Temps d'exécution", icon_name = "stopwatch", plotOutput("time_comp_plot", height = "280px"))
  ),
  div(class = "export-row",
      downloadButton("export_csv", "Exporter les résultats (CSV)",
                     class = "btn-export"))
)