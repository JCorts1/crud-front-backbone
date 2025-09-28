# Document Model
# This represents a single document with title, content, and images
# It handles communication with the Rails API backend

class window.Document extends Backbone.Model
  # Default attributes for a new document
  defaults:
    title: ''
    content: ''
    images: []

  # Define the API endpoint for this model
  # This tells Backbone where to send CRUD requests
  urlRoot: 'http://localhost:3000/api/v1/documents'

  # Validation rules for the document
  # This ensures data integrity before sending to server
  validate: (attrs) ->
    errors = {}

    # Title is required and must not be empty
    if not attrs.title or attrs.title.trim().length is 0
      errors.title = 'Title is required'

    # Content is required and must not be empty
    if not attrs.content or attrs.content.trim().length is 0
      errors.content = 'Content is required'

    # Return errors object if any errors exist, otherwise return nothing
    if Object.keys(errors).length > 0
      return errors

  # Override save method to handle file uploads
  # This is necessary because file uploads require FormData
  save: (attributes, options) ->
    # Get the form element if it exists (for file uploads)
    form = document.getElementById('document-form')

    if form and form.querySelector('input[type="file"]').files.length > 0
      # Use FormData for file uploads
      @saveWithFiles(attributes, options)
    else
      # Use standard Backbone save for text-only updates
      super(attributes, options)

  # Custom method to handle file uploads using FormData
  saveWithFiles: (attributes, options) ->
    # Create FormData object to handle file uploads
    formData = new FormData()

    # Add document attributes to FormData
    formData.append('document[title]', @get('title'))
    formData.append('document[content]', @get('content'))

    # Add image files to FormData
    fileInput = document.getElementById('images')
    if fileInput and fileInput.files.length > 0
      for file in fileInput.files
        formData.append('images[]', file)

    # Determine the HTTP method and URL
    method = if @isNew() then 'POST' else 'PUT'
    url = if @isNew() then @urlRoot else "#{@urlRoot}/#{@id}"

    # Make AJAX request with FormData
    $.ajax
      url: url
      type: method
      data: formData
      processData: false  # Don't process the data
      contentType: false  # Don't set content type (let browser set it)
      success: (response) =>
        @set(response)
        options.success?(response) if options.success
      error: (xhr) =>
        options.error?(xhr) if options.error