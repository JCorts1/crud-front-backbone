# Documents Collection
# This manages a collection of Document models
# It handles fetching all documents from the API and provides collection-wide operations

class window.Documents extends Backbone.Collection
  # Specify the model that this collection contains
  model: Document

  # Define the API endpoint for fetching all documents
  url: 'http://localhost:3000/api/v1/documents'

  # Comparator function to sort documents
  # This sorts documents by creation date, newest first
  comparator: (document) ->
    # Return negative date to sort in descending order (newest first)
    -new Date(document.get('created_at')).getTime()

  # Custom method to search documents by title or content
  # This provides client-side filtering without hitting the server
  search: (query) ->
    return @ if not query or query.trim().length is 0

    # Convert query to lowercase for case-insensitive search
    searchQuery = query.toLowerCase()

    # Filter documents that match the search query
    @filter (document) ->
      title = document.get('title').toLowerCase()
      content = document.get('content').toLowerCase()

      # Return true if query is found in title or content
      title.indexOf(searchQuery) isnt -1 or content.indexOf(searchQuery) isnt -1

  # Get documents created within a specific date range
  getByDateRange: (startDate, endDate) ->
    @filter (document) ->
      createdAt = new Date(document.get('created_at'))
      createdAt >= startDate and createdAt <= endDate

  # Get documents that have images attached
  getDocumentsWithImages: ->
    @filter (document) ->
      images = document.get('images')
      images and images.length > 0

  # Override fetch to handle errors gracefully
  fetch: (options = {}) ->
    # Add error handling to the options
    originalError = options.error

    options.error = (collection, response, opts) =>
      console.error 'Error fetching documents:', response
      # Call original error handler if provided
      originalError?(collection, response, opts)

    # Call the parent fetch method with enhanced options
    super(options)