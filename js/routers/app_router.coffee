# App Router
# This handles client-side routing and navigation between different views
# It manages the application's URL structure and view switching

class window.AppRouter extends Backbone.Router
  # Define the URL routes and their corresponding handler methods
  routes:
    '': 'showDocumentList'                    # Default route - shows document list
    'documents': 'showDocumentList'           # Explicit documents list route
    'documents/new': 'showNewDocumentForm'    # Route for creating new document
    'documents/:id/edit': 'showEditDocumentForm'  # Route for editing existing document

  # Initialize the router with the documents collection
  initialize: ->
    # Create the main documents collection that all views will share
    @documents = new Documents()

    # Start Backbone history to enable routing
    # pushState: true enables HTML5 history API (clean URLs without #)
    # root: '/' sets the base path for the application
    Backbone.history.start
      pushState: false  # Set to false to use hash-based routing for simplicity
      root: '/'

  # Route handler: Show the list of all documents
  showDocumentList: ->
    console.log 'Navigating to document list'

    # Clean up any existing views to prevent memory leaks
    @cleanupCurrentView()

    # Create and render the document list view
    @currentView = new DocumentListView
      collection: @documents
      router: @
    @currentView.render()

  # Route handler: Show form for creating a new document
  showNewDocumentForm: ->
    console.log 'Navigating to new document form'

    # Clean up any existing views
    @cleanupCurrentView()

    # Create a new empty document model
    newDocument = new Document()

    # Create and render the document form view
    @currentView = new DocumentFormView
      model: newDocument
      router: @
    @currentView.render()

  # Route handler: Show form for editing an existing document
  showEditDocumentForm: (id) ->
    console.log "Navigating to edit document form for ID: #{id}"

    # Clean up any existing views
    @cleanupCurrentView()

    # Try to find the document in the existing collection first
    document = @documents.get(id)

    if document
      # Document found in collection, show the form immediately
      @showDocumentForm(document)
    else
      # Document not in collection, fetch it from the server
      document = new Document(id: id)
      document.fetch
        success: =>
          @showDocumentForm(document)
        error: =>
          @showError('Document not found or failed to load.')
          @navigate '', trigger: true  # Redirect to list on error

  # Helper method to show the document form with a given model
  showDocumentForm: (document) ->
    @currentView = new DocumentFormView
      model: document
      router: @
    @currentView.render()

  # Clean up the current view to prevent memory leaks
  cleanupCurrentView: ->
    if @currentView
      # Remove the view and its event listeners
      @currentView.remove()
      @currentView = null

  # Display error messages to the user
  showError: (message) ->
    # Add error message to the app container
    $('#app-container').html """
      <div class="alert alert-danger alert-dismissible fade show" role="alert">
        #{message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
      </div>
    """

  # Override the navigate method to add logging
  navigate: (fragment, options) ->
    console.log "Navigating to: #{fragment}"
    super(fragment, options)