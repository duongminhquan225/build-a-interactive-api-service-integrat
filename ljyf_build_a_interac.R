# =============================================================================
# ljyf_build_a_interac.R
# =============================================================================
# This R script serves as a interactive API service integrator,
# which provides a user-friendly interface to interact with various APIs
# and performs tasks such as data retrieval, processing, and visualization.

# =============================================================================
# Load necessary packages
# =============================================================================
library(httr)  # for making HTTP requests
library(jsonlite)  # for handling JSON data
library( shiny )  # for building interactive web application
library(ggplot2)  # for data visualization
library(DT)  # for data table

# =============================================================================
# Define API endpoints and keys
# =============================================================================
api_endpoints <- list(
  "openweathermap" = list(
    endpoint = "http://api.openweathermap.org/data/2.5/weather",
    key = "YOUR_API_KEY"
  ),
  "googlemaps" = list(
    endpoint = "https://maps.googleapis.com/maps/api/geocode/json",
    key = "YOUR_API_KEY"
  )
)

# =============================================================================
# Create a Shiny application
# =============================================================================
ui <- fluidPage(
  # Header
  titlePanel("Interactive API Service Integrator"),
  
  # Sidebar
  sidebarLayout(
    sidebarPanel(
      selectInput("api", "Select API:", names(api_endpoints)),
      textInput("query", "Enter query:"),
      actionButton("submit", "Submit")
    ),
    
    # Main panel
    mainPanel(
      tabsetPanel(
        tabPanel("Data", DT::dataTableOutput("data")),
        tabPanel("Visualization", plotOutput("plot"))
      )
    )
  )
)

server <- function(input, output) {
  # Get API endpoint and key
  api <- reactive({
    api_endpoints[[input$api]]
  })
  
  # Make API request
  data <- eventReactive(input$submit, {
    req <- httr::GET(api()$endpoint, 
                     query = list(q = input$query, 
                                    units = "metric", 
                                    key = api()$key))
    jsonlite::fromJSON(httr::content(req, "text"))
  })
  
  # Process and visualize data
  output$data <- renderDataTable({
    data()
  })
  
  output$plot <- renderPlot({
    ggplot(data(), aes(x = lon, y = lat)) + 
      geom_point()
  })
}

# =============================================================================
# Run the Shiny application
# =============================================================================
shinyApp(ui = ui, server = server)