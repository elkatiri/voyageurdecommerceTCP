library(shiny)
library(leaflet)
library(ggplot2)
library(DT)
library(reticulate)
library(bslib)

# Palette & thème ggplot alignés avec le nouveau design (ui.R)
app_palette <- c("#0F766E", "#D97706", "#C2410C", "#123430", "#78716C")

theme_app <- function() {
  theme_minimal(base_size = 13) +
    theme(
      plot.title       = element_text(face = "bold", color = "#123430", size = 14),
      axis.title       = element_text(color = "#78716C"),
      axis.text        = element_text(color = "#78716C"),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "#E7E2D8"),
      legend.position  = "none"
    )
}

server <- function(input, output, session,
                   data_loader,
                   evaluation) {
  
  # Vérifier les modules Python
  stopifnot(!is.null(data_loader))
  stopifnot(!is.null(evaluation))
  
  # =====================================================
  # NAVIGATION
  # =====================================================
  
  output$tab_content <- renderUI({
    switch(input$main_tabs,
           "accueil" = accueil_ui,
           "donnees" = donnees_ui,
           "simulation" = simulation_ui,
           "resultats" = resultats_ui,
           "comparaison" = comparaison_ui
    )
  })
  
  # =====================================================
  # DONNEES
  # =====================================================
  
  dataset_data <- reactive({
    req(input$dataset_choice)
    
    data_loader$parse_tsp_file(
      input$dataset_choice
    )
  })
  
  output$dataset_info <- renderUI({
    data <- dataset_data()
    
    tagList(
      p(strong("Nom : "), data$name),
      p(strong("Nombre de points : "), data$dimension),
      p(strong("Type de distance : "), data$edge_weight_type),
      p(em("Unités TSPLIB, pas des kilomètres réels."))
    )
  })
  
  # Fonction de conversion des coordonnées
  get_coordinates <- function(data) {
    
    coords <- data$node_coord_section
    
    validate(
      need(!is.null(coords) && length(coords) > 0,
           "Aucune coordonnée disponible dans ce dataset.")
    )
    
    ids <- names(coords)
    
    validate(
      need(!is.null(ids) && length(ids) > 0,
           "Impossible de récupérer les identifiants des points.")
    )
    
    df <- data.frame(
      id = as.integer(ids),
      x = vapply(coords, function(p) as.numeric(p[[1]]), numeric(1)),
      y = vapply(coords, function(p) as.numeric(p[[2]]), numeric(1))
    )
    
    validate(
      need(nrow(df) > 0 && all(is.finite(df$x)) &&
             all(is.finite(df$y)),
           "Coordonnées invalides.")
    )
    
    df
  }
  
  # Normalisation pour Leaflet
  normalize_coordinates <- function(df) {
    
    max_x <- max(abs(df$x))
    max_y <- max(abs(df$y))
    
    df$lng <- if (max_x == 0) 0 else df$x / max_x * 0.1
    df$lat <- if (max_y == 0) 0 else df$y / max_y * 0.1
    
    df
  }
  
  output$points_map <- renderLeaflet({
    
    data <- dataset_data()
    
    df <- normalize_coordinates(
      get_coordinates(data)
    )
    
    leaflet(df) %>%
      addCircleMarkers(
        ~lng, ~lat,
        radius = ifelse(df$id == 1, 8, 5),
        label = ~paste("Point", id),
        color = ifelse(df$id == 1, "#DC2626", "#0F766E"),
        weight = 1.5,
        fillOpacity = 0.8
      ) %>%
      addLegend(
        "bottomright",
        colors = c("#DC2626", "#0F766E"),
        labels = c("Dépôt", "Client")
      )
  })
  
  # =====================================================
  # SIMULATION
  # =====================================================
  
  output$algo_params <- renderUI({
    
    req(input$algo_choice)
    
    if (input$algo_choice == "branch_bound") {
      
      numericInput(
        "bb_time_limit",
        "Limite de temps (secondes) :",
        value = 30, min = 1, max = 300
      )
      
    } else if (input$algo_choice == "genetic") {
      
      tagList(
        numericInput("ga_pop_size", "Taille population :",
                     100, min = 10, max = 1000),
        
        numericInput("ga_n_gen", "Nombre de générations :",
                     100, min = 1, max = 5000),
        
        numericInput("ga_mut_rate", "Taux de mutation :",
                     0.02, min = 0, max = 1, step = 0.01),
        
        numericInput("ga_seed", "Random Seed :", 42)
      )
      
    } else {
      p("Pas de paramètres supplémentaires.")
    }
  })
  
  output$algo_description <- renderUI({
    
    req(input$algo_choice)
    
    desc <- switch(input$algo_choice,
                   
                   "branch_bound" =
                     "Branch and Bound : méthode exacte qui explore un arbre de décision et élimine les branches non prometteuses.",
                   
                   "greedy" =
                     "Glouton : choisit à chaque étape le point non visité le plus proche.",
                   
                   "genetic" =
                     "Algorithme génétique : fait évoluer une population de solutions par sélection, croisement et mutation.",
                   
                   "Méthode non reconnue."
    )
    
    wellPanel(p(desc))
  })
  
  last_result <- reactiveVal(NULL)
  
  observeEvent(input$run_algo, {
    
    req(input$algo_choice, input$dataset_choice)
    
    params <- list()
    
    if (input$algo_choice == "branch_bound") {
      
      params$time_limit <- input$bb_time_limit
      
    } else if (input$algo_choice == "genetic") {
      
      params$pop_size <- as.integer(input$ga_pop_size)
      params$n_generations <- as.integer(input$ga_n_gen)
      params$mutation_rate <- input$ga_mut_rate
      params$random_seed <- as.integer(input$ga_seed)
    }
    
    tryCatch({
      
      withProgress(
        message = "Exécution de l'algorithme...",
        value = 0,
        {
          
          res <- evaluation$execute_algorithm(
            input$algo_choice,
            input$dataset_choice,
            params
          )
          
          last_result(res)
          
          # Sélection de l'onglet résultats
          updateTabsetPanel(
            session,
            "main_tabs",
            selected = "resultats"
          )
        }
      )
      
    }, error = function(e) {
      
      showNotification(
        paste("Erreur :", conditionMessage(e)),
        type = "error",
        duration = NULL
      )
    })
  })
  
  # =====================================================
  # RESULTATS : KPI
  # =====================================================
  
  output$kpi_distance <- renderUI({
    res <- last_result()
    req(res)
    stat_block("Distance totale",
               format(round(res$total_distance, 2), big.mark = " "),
               "unités TSPLIB", icon_name = "route", accent = "blue")
  })
  
  output$kpi_time <- renderUI({
    res <- last_result()
    req(res)
    stat_block("Temps d'exécution",
               paste(round(res$execution_time, 3), "s"),
               icon_name = "clock", accent = "blue")
  })
  
  output$kpi_points <- renderUI({
    res <- last_result()
    req(res)
    stat_block("Points visités", res$number_of_points,
               icon_name = "location-dot", accent = "blue")
  })
  
  output$kpi_status <- renderUI({
    res <- last_result()
    req(res)
    
    if (res$optimality_status == "optimal") {
      stat_block("Statut", "Optimal", "Optimum prouvé",
                 tone = "success", icon_name = "circle-check")
    } else if (res$optimality_status == "time_limit") {
      stat_block("Statut", "Limite temps", "Arrêt à la limite de temps",
                 tone = "warning", icon_name = "hourglass-half")
    } else {
      stat_block("Statut", "Approché", "Non prouvé optimal",
                 tone = "primary", icon_name = "circle-check")
    }
  })
  
  # =====================================================
  # CARTE DE LA ROUTE
  # =====================================================
  
  output$route_map <- renderLeaflet({
    
    res <- last_result()
    validate(need(!is.null(res),
                  "Aucun résultat pour l'instant : lancez d'abord une simulation."))
    
    data <- dataset_data()
    coords <- get_coordinates(data)
    
    route <- as.integer(unlist(res$route))
    
    validate(
      need(length(route) > 0,
           "Aucun itinéraire disponible."),
      
      need(!anyNA(route),
           "La route contient des identifiants invalides."),
      
      need(all(route %in% coords$id),
           "Certains points de la route sont absents du dataset.")
    )
    
    df_route <- coords[
      match(route, coords$id),
      ,
      drop = FALSE
    ]
    
    validate(
      need(nrow(df_route) == length(route),
           "Impossible de construire la route.")
    )
    
    # Retour au dépôt
    df_route <- rbind(
      df_route,
      df_route[1, , drop = FALSE]
    )
    
    df_route <- normalize_coordinates(df_route)
    
    df_route$order <- seq_len(nrow(df_route)) - 1
    
    leaflet(df_route) %>%
      addPolylines(
        ~lng, ~lat,
        color = "#0F766E",
        weight = 3,
        opacity = 0.85
      ) %>%
      addCircleMarkers(
        ~lng, ~lat,
        radius = 4,
        color = "#123430",
        label = ~paste("Ordre :", order, "| Point :", id)
      ) %>%
      addCircleMarkers(
        lng = df_route$lng[1],
        lat = df_route$lat[1],
        radius = 8,
        color = "#DC2626",
        weight = 1.5,
        fillOpacity = 0.9,
        label = "DÉPÔT"
      )
  })
  
  # =====================================================
  # DETAILS DES RESULTATS
  # =====================================================
  
  output$result_details <- renderTable({
    
    res <- last_result()
    validate(need(!is.null(res),
                  "Aucun résultat pour l'instant : lancez d'abord une simulation."))
    
    data.frame(
      Propriete = c(
        "Algorithme",
        "Dataset",
        "Points",
        "Distance",
        "Temps (s)",
        "Statut optimal",
        "Complété"
      ),
      
      Valeur = c(
        as.character(res$algorithm),
        as.character(res$dataset),
        as.character(res$number_of_points),
        as.character(res$total_distance),
        as.character(round(res$execution_time, 4)),
        as.character(res$optimality_status),
        as.character(res$completion_status)
      )
    )
  })
  
  # =====================================================
  # HISTORIQUE GENETIQUE
  # =====================================================
  
  output$ga_history_plot <- renderUI({
    
    res <- last_result()
    req(res)
    
    history <- unlist(res$fitness_history)
    
    if (length(history) == 0) {
      return(p("Aucun historique génétique disponible."))
    }
    
    plotOutput("ga_plot")
  })
  
  output$ga_plot <- renderPlot({
    
    res <- last_result()
    req(res)
    
    history <- as.numeric(unlist(res$fitness_history))
    
    validate(
      need(length(history) > 0,
           "Aucun historique disponible.")
    )
    
    df <- data.frame(
      Gen = seq_along(history),
      Fitness = history
    )
    
    ggplot(df, aes(x = Gen, y = Fitness)) +
      geom_line(color = "#0F766E", linewidth = 1) +
      theme_app() +
      labs(
        title = "Évolution du Fitness",
        x = "Génération",
        y = "Fitness (1/Distance)"
      )
  })
  
  # =====================================================
  # COMPARAISON
  # =====================================================
  
  comp_results <- reactiveVal(NULL)
  
  observeEvent(input$run_all, {

    req(input$comp_dataset_choice)

    params <- list(
      time_limit = 10,
      pop_size = 100L,
      n_generations = 100L,
      mutation_rate = 0.02,
      random_seed = 42L
    )
    
    tryCatch({
      
      withProgress(
        message = "Comparaison en cours...",
        value = 0,
        {
          
          res_list <- evaluation$run_comprehensive_evaluation(
            input$comp_dataset_choice,
            params
          )
          
          validate(
            need(length(res_list) > 0,
                 "Aucun résultat de comparaison.")
          )
          
          df_comp <- data.frame(
            Algorithme = vapply(
              res_list,
              function(x) as.character(x$algorithm),
              character(1)
            ),
            
            Distance = vapply(
              res_list,
              function(x) as.numeric(x$total_distance),
              numeric(1)
            ),
            
            Temps_s = vapply(
              res_list,
              function(x) as.numeric(x$execution_time),
              numeric(1)
            ),
            
            Statut = vapply(
              res_list,
              function(x) as.character(x$optimality_status),
              character(1)
            )
          )
          
          comp_results(df_comp)
        }
      )
      
    }, error = function(e) {
      
      showNotification(
        paste("Erreur comparaison :", conditionMessage(e)),
        type = "error",
        duration = NULL
      )
    })
  })
  
  output$comparison_table <- renderDT({
    
    req(comp_results())
    
    datatable(
      comp_results(),
      rownames = FALSE,
      options = list(dom = "t")
    )
  })
  
  output$dist_comp_plot <- renderPlot({
    
    df <- comp_results()
    req(df)
    
    ggplot(df, aes(x = Algorithme, y = Distance,
                   fill = Algorithme)) +
      geom_col(width = 0.6) +
      theme_app() +
      scale_fill_manual(
        values = rep_len(app_palette, length(unique(df$Algorithme)))
      ) +
      labs(
        title = "Comparaison des Distances",
        y = "Distance Totale"
      )
  })
  
  output$time_comp_plot <- renderPlot({
    
    df <- comp_results()
    req(df)
    
    ggplot(df, aes(x = Algorithme, y = Temps_s,
                   fill = Algorithme)) +
      geom_col(width = 0.6) +
      theme_app() +
      scale_fill_manual(
        values = rep_len(app_palette, length(unique(df$Algorithme)))
      ) +
      labs(
        title = "Comparaison du Temps d'Exécution",
        y = "Secondes"
      )
  })
  
  # =====================================================
  # EXPORT CSV
  # =====================================================
  
  output$export_csv <- downloadHandler(
    
    filename = function() {
      paste0("tsp-results-", Sys.Date(), ".csv")
    },
    
    content = function(file) {
      
      req(comp_results())
      
      write.csv(
        comp_results(),
        file,
        row.names = FALSE
      )
    }
  )
}