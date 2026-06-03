# app_ui.R

app_ui <- function() {
  shiny::fluidPage(
    shiny::titlePanel("ER injuries explorer"),
    shiny::tabsetPanel(
      shiny::tabPanel(
        "Data summary",
        shiny::sidebarLayout(
          shiny::sidebarPanel(
            shiny::selectInput(
              "cat_var",
              "choose one categorical variable",
              choices = c("sex", "race", "body_part", "diag", "location"),
              selected = "body_part"
            ),
            shiny::selectInput(
              "num_var",
              "choose one numeric variable",
              choices = c("age", "weight"),
              selected = "age"
            )
          ),
          shiny::mainPanel(
            shiny::verbatimTextOutput("basic_info"),
            shiny::plotOutput("bar_plot"),
            shiny::plotOutput("hist_plot")
          )
        )
      ),
      shiny::tabPanel(
        "Narrative by body part",
        shiny::sidebarLayout(
          shiny::sidebarPanel(
            shiny::selectInput("part", "choose body part", choices = NULL)
          ),
          shiny::mainPanel(
            shiny::textOutput("n_count"),
            DT::DTOutput("narr_table")
          )
        )
      ),
      shiny::tabPanel(
        "Extra tab",
        shiny::plotOutput("extra_plot")
      )
    )
  )
}
