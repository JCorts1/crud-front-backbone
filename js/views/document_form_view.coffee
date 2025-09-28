# Document Form View
# This view handles both creating new documents and editing existing ones
# It manages form validation, submission, and file uploads

class window.DocumentFormView extends Backbone.View
  # The HTML element that will contain this view
  el: '#app-container'

  # Template for the document form
  template: _.template($('#document-form-template').html())

  # Event handlers for form interactions
  events:
    'submit #document-form': 'saveDocument'
    'click #back-to-list-btn': 'backToList'
    'change #images': 'previewImages'

  # Initialize the view with a document model
  initialize: (options) ->
    @model = options.model
    @router = options.router

    # Listen for model changes and validation errors
    @listenTo @model, 'change', @render
    @listenTo @model, 'invalid', @showValidationErrors

  # Render the form with current model data
  render: ->
    # Get model data for the template, handling both new and existing documents
    data = @model.toJSON()

    # Render the template with document data
    @$el.html @template(data)

    return @

  # Handle form submission
  saveDocument: (e) ->
    e.preventDefault()

    # Get form data
    formData = @getFormData()

    # Set the form data on the model
    @model.set formData

    # Validate the model before saving
    if @model.isValid()
      # Show loading state
      @showLoading(true)

      # Save the model to the server
      @model.save null,
        success: =>
          @showLoading(false)
          @showSuccess('Document saved successfully!')
          # Navigate back to the list after a short delay
          setTimeout =>
            @router.navigate '', trigger: true
          , 1500
        error: (model, response) =>
          @showLoading(false)
          @showError('Failed to save document. Please try again.')
          console.error 'Save error:', response

  # Extract data from the form
  getFormData: ->
    title: @$('#title').val().trim()
    content: @$('#content').val().trim()

  # Handle navigation back to the document list
  backToList: (e) ->
    e.preventDefault()
    @router.navigate '', trigger: true

  # Preview selected images before upload
  previewImages: (e) ->
    files = e.target.files
    return unless files.length > 0

    # Create preview container if it doesn't exist
    unless @$('#image-preview').length
      @$('#images').after('<div id="image-preview" class="mt-3"></div>')

    $preview = @$('#image-preview')
    $preview.empty()

    # Add a label for the preview section
    $preview.append('<label class="form-label">Image Preview:</label><div class="row" id="preview-images"></div>')

    # Process each selected file
    Array.from(files).forEach (file, index) =>
      return unless file.type.startsWith('image/')

      reader = new FileReader()
      reader.onload = (event) ->
        $('#preview-images').append """
          <div class="col-md-3 mb-2">
            <img src="#{event.target.result}" class="img-thumbnail" alt="Preview #{index + 1}">
            <small class="d-block text-muted text-center mt-1">#{file.name}</small>
          </div>
        """
      reader.readAsDataURL(file)

  # Show/hide loading state on the form
  showLoading: (isLoading) ->
    $submitBtn = @$('button[type="submit"]')
    if isLoading
      $submitBtn.prop('disabled', true).text('Saving...')
      @$el.addClass('loading')
    else
      $submitBtn.prop('disabled', false).text('Save Document')
      @$el.removeClass('loading')

  # Display validation errors from the model
  showValidationErrors: (model, errors) ->
    @clearErrors()

    # Show each validation error
    for field, message of errors
      $field = @$("##{field}")
      $field.addClass('is-invalid')
      $field.after("<div class='invalid-feedback'>#{message}</div>")

  # Clear all validation error displays
  clearErrors: ->
    @$('.is-invalid').removeClass('is-invalid')
    @$('.invalid-feedback').remove()

  # Display success messages
  showSuccess: (message) ->
    @$el.prepend """
      <div class="alert alert-success alert-dismissible fade show" role="alert">
        #{message}
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
      </div>
    """

  # Display error messages
  showError: (message) ->
    @$el.prepend """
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