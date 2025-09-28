# Document List View
# This view manages the display of all documents in a list format
# It handles rendering the list container and individual document items

class window.DocumentListView extends Backbone.View
  # The HTML element that will contain this view
  el: '#app-container'

  # Template for the overall list layout
  template: _.template($('#document-list-template').html())

  # Event handlers for user interactions
  events:
    'click #new-document-btn': 'createNewDocument'

  # Initialize the view with a collection of documents
  initialize: (options) ->
    @collection = options.collection

    # Listen for changes in the collection and re-render when they occur
    @listenTo @collection, 'add remove reset', @renderDocuments
    @listenTo @collection, 'sync', @renderDocuments

    # Store reference to the router for navigation
    @router = options.router

  # Render the main container and fetch documents
  render: ->
    # Render the main template with the list container
    @$el.html @template()

    # Fetch documents from the server
    @collection.fetch
      success: =>
        @renderDocuments()
      error: =>
        @showError('Failed to load documents. Please try again.')

    return @

  # Render individual document items in the list
  renderDocuments: ->
    $documentsList = @$('#documents-list')
    $documentsList.empty()

    if @collection.length is 0
      # Show message when no documents exist
      $documentsList.html '''
        <div class="text-center py-5">
          <h4 class="text-muted">No documents yet</h4>
          <p class="text-muted">Click "New Document" to get started!</p>
        </div>
      '''
    else
      # Render each document as an item view
      @collection.each (document) =>
        itemView = new DocumentItemView
          model: document
          router: @router
        $documentsList.append itemView.render().el

  # Handle creating a new document
  createNewDocument: (e) ->
    e.preventDefault()
    # Navigate to the new document form
    @router.navigate 'documents/new', trigger: true

  # Display error messages to the user
  showError: (message) ->
    errorHtml = """
      <div class="alert alert-danger alert-dismissible fade show" role="alert">
        #{message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
      </div>
    """
    @$el.prepend errorHtml

  # Clean up when the view is removed
  remove: ->
    # Remove event listeners to prevent memory leaks
    @stopListening()
    super()