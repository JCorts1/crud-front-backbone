# Document Item View
# This view represents a single document in the list
# It handles displaying document information and user interactions like edit/delete

class window.DocumentItemView extends Backbone.View
  # This view creates its own HTML element
  tagName: 'div'

  # Template for rendering a single document item
  template: _.template($('#document-item-template').html())

  # Event handlers for user interactions on this document item
  events:
    'click .edit-btn': 'editDocument'
    'click .delete-btn': 'deleteDocument'

  # Initialize the view with a document model
  initialize: (options) ->
    @router = options.router

    # Listen for changes to the model and re-render when they occur
    @listenTo @model, 'change', @render
    @listenTo @model, 'destroy', @remove

  # Render the document item using the template
  render: ->
    # Get all model attributes for the template
    data = @model.toJSON()

    # Render the template with the document data
    @$el.html @template(data)

    return @

  # Handle editing a document
  editDocument: (e) ->
    e.preventDefault()
    e.stopPropagation()

    # Get the document ID from the button's data attribute
    documentId = $(e.currentTarget).data('id')

    # Navigate to the edit form for this document
    @router.navigate "documents/#{documentId}/edit", trigger: true

  # Handle deleting a document
  deleteDocument: (e) ->
    e.preventDefault()
    e.stopPropagation()

    # Show confirmation dialog before deleting
    if confirm('Are you sure you want to delete this document? This action cannot be undone.')
      # Show loading state
      @$el.addClass('loading')

      # Delete the document from the server
      @model.destroy
        success: =>
          # Document will be automatically removed from DOM due to 'destroy' event listener
          @showSuccess('Document deleted successfully!')
        error: =>
          @$el.removeClass('loading')
          @showError('Failed to delete document. Please try again.')

  # Display success messages
  showSuccess: (message) ->
    # Find the app container to show the message
    $('#app-container').prepend """
      <div class="alert alert-success alert-dismissible fade show" role="alert">
        #{message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
      </div>
    """

  # Display error messages
  showError: (message) ->
    # Find the app container to show the message
    $('#app-container').prepend """
      <div class="alert alert-danger alert-dismissible fade show" role="alert">
        #{message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
      </div>
    """

  # Clean up when the view is removed
  remove: ->
    # Remove event listeners to prevent memory leaks
    @stopListening()
    super()