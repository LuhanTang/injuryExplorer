# run_app.R

#' Run the injury explorer Shiny app
#'
#' @export
run_app <- function() {
  injuries <- load_injuries_data()

  # Change these variables to factors so they are easier to summarize.
  injuries$sex <- as.factor(injuries$sex)
  injuries$race <- as.factor(injuries$race)
  injuries$body_part <- as.factor(injuries$body_part)
  injuries$diag <- as.factor(injuries$diag)
  injuries$location <- as.factor(injuries$location)

  bigger_plot_text <- ggplot2::theme_minimal(base_size = 16) +
    ggplot2::theme(
      plot.title = ggplot2::element_text(size = 20, face = "bold"),
      axis.title = ggplot2::element_text(size = 16),
      axis.text = ggplot2::element_text(size = 14)
    )

  app_server <- function(input, output, session) {
    shiny::updateSelectInput(
      session,
      "part",
      choices = sort(unique(as.character(injuries$body_part))),
      selected = sort(unique(as.character(injuries$body_part)))[1]
    )

    output$basic_info <- shiny::renderPrint({
      cat("rows:", nrow(injuries), "\n")
      cat("columns:", ncol(injuries), "\n")
    })

    output$bar_plot <- shiny::renderPlot({
      bar_data <- as.data.frame(table(injuries[[input$cat_var]], useNA = "ifany"))
      names(bar_data) <- c("category", "n")
      bar_data$category <- factor(
        bar_data$category,
        levels = bar_data$category[order(bar_data$n)]
      )

      ggplot2::ggplot(bar_data, ggplot2::aes_string(x = "category", y = "n")) +
        ggplot2::geom_col(fill = "steelblue") +
        ggplot2::coord_flip() +
        ggplot2::labs(x = input$cat_var, y = "count", title = "category count") +
        bigger_plot_text
    })

    output$hist_plot <- shiny::renderPlot({
      hist_data <- data.frame(value = injuries[[input$num_var]])

      ggplot2::ggplot(hist_data, ggplot2::aes_string(x = "value")) +
        ggplot2::geom_histogram(bins = 25, fill = "tomato", color = "white") +
        ggplot2::labs(x = input$num_var, y = "freq", title = "histogram") +
        bigger_plot_text
    })

    part_data <- shiny::reactive({
      matched <- injuries[as.character(injuries$body_part) == input$part, ]
      matched[, c("age", "sex", "race", "body_part", "diag", "location", "narrative")]
    })

    output$n_count <- shiny::renderText({
      paste("matched cases:", nrow(part_data()))
    })

    output$narr_table <- DT::renderDT({
      DT::datatable(part_data(), options = list(pageLength = 10), rownames = FALSE)
    })

    output$extra_plot <- shiny::renderPlot({
      top_parts <- as.data.frame(table(injuries$body_part))
      names(top_parts) <- c("body_part", "n")
      top_parts <- top_parts[order(top_parts$n, decreasing = TRUE), ]
      top_parts <- utils::head(top_parts, 10)
      top_parts$body_part <- factor(
        top_parts$body_part,
        levels = top_parts$body_part[order(top_parts$n)]
      )

      ggplot2::ggplot(top_parts, ggplot2::aes_string(x = "body_part", y = "n")) +
        ggplot2::geom_col(fill = "darkorange") +
        ggplot2::coord_flip() +
        ggplot2::labs(title = "Top 10 body parts", x = "body part", y = "count") +
        bigger_plot_text
    })
  }

  shiny::shinyApp(ui = app_ui(), server = app_server)
}
