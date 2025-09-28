# Main Application Entry Point
# This is the starting point of our Backbone.js application
# It initializes the router and sets up global configuration

# Wait for the DOM to be fully loaded before starting the app
$ ->
  console.log 'Documentation App starting...'

  # Configure Backbone to send CSRF tokens with requests (if needed)
  # This is important for Rails applications that have CSRF protection enabled
  $.ajaxSetup
    beforeSend: (xhr, settings) ->
      # Add any global AJAX setup here
      xhr.setRequestHeader('Accept', 'application/json')

  # Configure Backbone.sync to handle JSON responses properly
  # Override the default sync method to add better error handling
  originalSync = Backbone.sync
  Backbone.sync = (method, model, options) ->
    # Add default error handling
    originalError = options.error
    options.error = (xhr, textStatus, errorThrown) ->
      console.error "Backbone sync error:", method, model, xhr.status, textStatus
      originalError?(xhr, textStatus, errorThrown)

    # Call the original sync method
    originalSync(method, model, options)

  # Initialize the main application router
  # This starts the client-side routing system
  window.app =
    router: new AppRouter()

  console.log 'Documentation App initialized successfully!'

# Global error handler for unhandled JavaScript errors
window.onerror = (message, source, lineno, colno, error) ->
  console.error 'Global error:', message, 'at', source, lineno, colno
  # You can add error reporting service here if needed
  return false

# Handle unhandled promise rejections
window.addEventListener 'unhandledrejection', (event) ->
  console.error 'Unhandled promise rejection:', event.reason
  # You can add error reporting service here if needed