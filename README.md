# Documentation App - Frontend (Backbone.js with CoffeeScript)

This is the frontend for a simple documentation application built with Backbone.js and CoffeeScript. It provides a single-page application (SPA) interface for creating, reading, updating, and deleting documents with text content and image attachments.

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Technologies Used](#technologies-used)
3. [Setup Instructions](#setup-instructions)
4. [File Structure](#file-structure)
5. [Backbone.js Concepts](#backbonejs-concepts)
6. [CoffeeScript Files Explained](#coffeescript-files-explained)
7. [HTML Templates](#html-templates)
8. [CSS Styling](#css-styling)
9. [Application Flow](#application-flow)
10. [How Data Flows](#how-data-flows)
11. [Router and Navigation](#router-and-navigation)
12. [Event Handling](#event-handling)
13. [AJAX and API Communication](#ajax-and-api-communication)
14. [Running the Application](#running-the-application)
15. [Troubleshooting](#troubleshooting)

## Architecture Overview

This frontend follows the **Model-View-Controller (MVC)** pattern using Backbone.js:

- **Models**: Represent data (Document)
- **Collections**: Manage groups of models (Documents)
- **Views**: Handle user interface and user interactions
- **Router**: Manages client-side routing and navigation
- **Templates**: Define HTML structure for views

The application communicates with a Rails API backend running on port 3000.

## Technologies Used

### Core Libraries

- **Backbone.js 1.4.1**: Provides structure to web applications with models, views, collections, and routing
- **Underscore.js 1.13.4**: Utility library that provides functional programming helpers
- **jQuery 3.6.0**: Simplifies DOM manipulation and AJAX requests
- **CoffeeScript 2.6.1**: Compiles to JavaScript with cleaner syntax

### UI Framework

- **Bootstrap 5.1.3**: Responsive CSS framework for styling and layout

### Why These Technologies?

1. **Backbone.js**: Lightweight, flexible, and provides just enough structure without being opinionated
2. **CoffeeScript**: More readable syntax, especially for object-oriented programming
3. **Bootstrap**: Quick, professional-looking UI components
4. **jQuery**: Simplifies DOM manipulation and AJAX (required by Backbone.js)

## Setup Instructions

### Prerequisites

- A modern web browser (Chrome, Firefox, Safari, Edge)
- Backend API running on `http://localhost:3000` (see Backend README)
- A local web server (for file:// protocol issues)

### Step 1: Navigate to Frontend Directory

```bash
cd Frontend
```

### Step 2: Serve the Files

You can use any local web server. Here are several options:

#### Option 1: Python (if installed)
```bash
# Python 3
python -m http.server 3001

# Python 2
python -m SimpleHTTPServer 3001
```

#### Option 2: Node.js http-server (if Node.js is installed)
```bash
# Install globally first
npm install -g http-server

# Then serve
http-server -p 3001
```

#### Option 3: PHP (if installed)
```bash
php -S localhost:3001
```

### Step 3: Open in Browser

Navigate to `http://localhost:3001` in your web browser.

### Current Implementation Status

**✅ Working Features:**
- ✅ **Full CRUD Operations**: Create, Read, Update, Delete documents
- ✅ **Image Upload & Display**: Upload multiple images per document with thumbnail previews
- ✅ **Form Validation**: Client-side validation with error display
- ✅ **Real-time UI Updates**: Automatic collection synchronization
- ✅ **Client-side Routing**: Hash-based navigation (documents/new, documents/:id/edit)
- ✅ **Responsive Interface**: Bootstrap-based UI that works on mobile and desktop
- ✅ **Loading States**: Visual feedback during save operations
- ✅ **Error Handling**: Graceful error handling with user-friendly messages

**📝 Note on CoffeeScript vs JavaScript:**
The app currently uses a JavaScript implementation (`js/app.js`) for maximum compatibility. The CoffeeScript files are included and documented for learning purposes. The JavaScript version provides complete functionality including:
- Full document CRUD operations
- Image upload with FormData
- File preview functionality
- Proper Backbone view lifecycle management

## File Structure

```
Frontend/
├── index.html                           # Main HTML file
├── css/
│   └── styles.css                       # Custom styles
├── js/
│   ├── models/
│   │   └── document.coffee             # Document model
│   ├── collections/
│   │   └── documents.coffee            # Documents collection
│   ├── views/
│   │   ├── document_list_view.coffee   # List view
│   │   ├── document_item_view.coffee   # Individual item view
│   │   └── document_form_view.coffee   # Form view
│   ├── routers/
│   │   └── app_router.coffee           # Application router
│   └── app.coffee                      # Application entry point
└── README.md                           # This file
```

## Backbone.js Concepts

Before diving into the code, let's understand the key Backbone.js concepts:

### Models

Models represent data and business logic. In our app, the `Document` model represents a single document with properties like title, content, and images.

```coffeescript
# Example: Creating a document
doc = new Document(title: "My Document", content: "Some content")
```

### Collections

Collections are ordered sets of models. Our `Documents` collection manages multiple `Document` models.

```coffeescript
# Example: Creating a collection
docs = new Documents()
docs.fetch()  # Load from server
```

### Views

Views handle the presentation layer and user interactions. They listen to model/collection changes and update the DOM accordingly.

```coffeescript
# Example: Creating a view
view = new DocumentListView(collection: docs)
view.render()
```

### Events

Backbone.js uses an event-driven architecture. Views can listen to model changes, user interactions, and custom events.

### Router

The router manages client-side navigation and maps URLs to functions.

## CoffeeScript Files Explained

### 1. Document Model (`js/models/document.coffee`)

This file defines what a document is and how it behaves.

#### Key Components:

```coffeescript
class window.Document extends Backbone.Model
```

**Explanation**: Creates a `Document` class that inherits from `Backbone.Model`. The `window.` prefix makes it globally accessible.

```coffeescript
defaults:
  title: ''
  content: ''
  images: []
```

**Explanation**: Default values for new documents. When you create `new Document()`, these are the initial values.

```coffeescript
urlRoot: 'http://localhost:3000/api/v1/documents'
```

**Explanation**: Base URL for API requests. Backbone automatically appends the model ID for specific documents.

#### Validation Function:

```coffeescript
validate: (attrs) ->
  errors = {}
  if not attrs.title or attrs.title.trim().length is 0
    errors.title = 'Title is required'
  if not attrs.content or attrs.content.trim().length is 0
    errors.content = 'Content is required'
  if Object.keys(errors).length > 0
    return errors
```

**What this does**:
1. Creates an empty `errors` object
2. Checks if title is empty or only whitespace
3. Checks if content is empty or only whitespace
4. Returns errors if any exist, otherwise returns nothing (valid)

#### File Upload Handling:

The model overrides the `save` method to handle file uploads using `FormData`:

```coffeescript
save: (attributes, options) ->
  form = document.getElementById('document-form')
  if form and form.querySelector('input[type="file"]').files.length > 0
    @saveWithFiles(attributes, options)
  else
    super(attributes, options)
```

**Why this is needed**: Regular AJAX requests can't handle file uploads. We need to use `FormData` and special AJAX settings.

### 2. Documents Collection (`js/collections/documents.coffee`)

This manages multiple documents and provides collection-wide operations.

#### Key Components:

```coffeescript
class window.Documents extends Backbone.Collection
  model: Document
  url: 'http://localhost:3000/api/v1/documents'
```

**Explanation**:
- `model: Document` tells Backbone that this collection contains `Document` models
- `url` specifies where to fetch all documents

#### Sorting:

```coffeescript
comparator: (document) ->
  -new Date(document.get('created_at')).getTime()
```

**Explanation**: Sorts documents by creation date, newest first. The negative sign reverses the order.

#### Search Functionality:

```coffeescript
search: (query) ->
  return @ if not query or query.trim().length is 0
  searchQuery = query.toLowerCase()
  @filter (document) ->
    title = document.get('title').toLowerCase()
    content = document.get('content').toLowerCase()
    title.indexOf(searchQuery) isnt -1 or content.indexOf(searchQuery) isnt -1
```

**What this does**:
1. Returns all documents if no query
2. Converts query to lowercase for case-insensitive search
3. Filters documents where title or content contains the query

### 3. Document List View (`js/views/document_list_view.coffee`)

This view displays the list of all documents.

#### Key Components:

```coffeescript
class window.DocumentListView extends Backbone.View
  el: '#app-container'
  template: _.template($('#document-list-template').html())
```

**Explanation**:
- `el: '#app-container'` means this view will render inside the element with ID `app-container`
- `template` compiles the HTML template for reuse

#### Event Binding:

```coffeescript
events:
  'click #new-document-btn': 'createNewDocument'
```

**Explanation**: When someone clicks the element with ID `new-document-btn`, call the `createNewDocument` method.

#### Initialization:

```coffeescript
initialize: (options) ->
  @collection = options.collection
  @listenTo @collection, 'add remove reset', @renderDocuments
  @listenTo @collection, 'sync', @renderDocuments
  @router = options.router
```

**What this does**:
1. Stores the collection passed in
2. Listens for collection changes (`add`, `remove`, `reset`) and re-renders when they happen
3. Listens for `sync` events (successful server communication)
4. Stores router reference for navigation

#### Rendering Logic:

```coffeescript
render: ->
  @$el.html @template()
  @collection.fetch
    success: =>
      @renderDocuments()
    error: =>
      @showError('Failed to load documents. Please try again.')
  return @
```

**Step-by-step**:
1. `@$el.html @template()` - Replace the container's HTML with the template
2. `@collection.fetch` - Make AJAX request to load documents from server
3. On success, call `@renderDocuments()`
4. On error, show error message
5. Return `@` for method chaining

### 4. Document Item View (`js/views/document_item_view.coffee`)

This view represents a single document in the list.

#### Key Features:

```coffeescript
class window.DocumentItemView extends Backbone.View
  tagName: 'div'
  template: _.template($('#document-item-template').html())
```

**Explanation**:
- `tagName: 'div'` creates a new `<div>` element for this view
- Each document item gets its own DOM element

#### Event Handling:

```coffeescript
events:
  'click .edit-btn': 'editDocument'
  'click .delete-btn': 'deleteDocument'
```

**How this works**:
- When edit button is clicked, navigate to edit form
- When delete button is clicked, show confirmation and delete if confirmed

#### Model Listening:

```coffeescript
initialize: (options) ->
  @router = options.router
  @listenTo @model, 'change', @render
  @listenTo @model, 'destroy', @remove
```

**What this does**:
1. When model changes, automatically re-render the view
2. When model is destroyed, remove the view from DOM

### 5. Document Form View (`js/views/document_form_view.coffee`)

This view handles both creating new documents and editing existing ones.

#### Form Handling:

```coffeescript
events:
  'submit #document-form': 'saveDocument'
  'click #back-to-list-btn': 'backToList'
  'change #images': 'previewImages'
```

**Event explanations**:
- `submit` - When form is submitted, call `saveDocument`
- `click #back-to-list-btn` - Navigate back to document list
- `change #images` - When files are selected, show preview

#### Form Submission:

```coffeescript
saveDocument: (e) ->
  e.preventDefault()
  formData = @getFormData()
  @model.set formData
  if @model.isValid()
    @showLoading(true)
    @model.save null,
      success: =>
        @showLoading(false)
        @showSuccess('Document saved successfully!')
        setTimeout =>
          @router.navigate '', trigger: true
        , 1500
      error: (model, response) =>
        @showLoading(false)
        @showError('Failed to save document. Please try again.')
```

**Step-by-step process**:
1. `e.preventDefault()` - Stop normal form submission
2. `@getFormData()` - Extract data from form fields
3. `@model.set formData` - Update model with form data
4. `@model.isValid()` - Check if data passes validation
5. If valid, show loading state and save to server
6. On success, show message and navigate back to list
7. On error, hide loading and show error message

#### Image Preview:

```coffeescript
previewImages: (e) ->
  files = e.target.files
  return unless files.length > 0
  # ... code to show image previews
```

**Purpose**: When users select images, show thumbnail previews before uploading.

### 6. App Router (`js/routers/app_router.coffee`)

The router manages navigation and URL handling.

#### Route Definitions:

```coffeescript
routes:
  '': 'showDocumentList'
  'documents': 'showDocumentList'
  'documents/new': 'showNewDocumentForm'
  'documents/:id/edit': 'showEditDocumentForm'
```

**URL Mapping**:
- `#` or `#documents` → Show document list
- `#documents/new` → Show new document form
- `#documents/123/edit` → Show edit form for document 123

#### Navigation Logic:

```coffeescript
showDocumentList: ->
  console.log 'Navigating to document list'
  @cleanupCurrentView()
  @currentView = new DocumentListView
    collection: @documents
    router: @
  @currentView.render()
```

**What happens**:
1. Log navigation for debugging
2. Clean up any existing view to prevent memory leaks
3. Create new document list view
4. Pass collection and router references
5. Render the view

#### View Cleanup:

```coffeescript
cleanupCurrentView: ->
  if @currentView
    @currentView.remove()
    @currentView = null
```

**Why this is important**: Without cleanup, old views stay in memory and can cause memory leaks and unexpected behavior.

### 7. Application Entry Point (`js/app.coffee`)

This file initializes the application.

#### DOM Ready:

```coffeescript
$ ->
  console.log 'Documentation App starting...'
  # ... initialization code
```

**Explanation**: `$ ->` is CoffeeScript syntax for `$(document).ready()` - runs when DOM is loaded.

#### AJAX Setup:

```coffeescript
$.ajaxSetup
  beforeSend: (xhr, settings) ->
    xhr.setRequestHeader('Accept', 'application/json')
```

**Purpose**: Ensures all AJAX requests include proper headers.

#### Error Handling:

```coffeescript
window.onerror = (message, source, lineno, colno, error) ->
  console.error 'Global error:', message, 'at', source, lineno, colno
  return false
```

**Purpose**: Catches and logs any JavaScript errors for debugging.

## HTML Templates

The `index.html` file contains templates defined in `<script type="text/template">` tags:

### Document List Template

```html
<script type="text/template" id="document-list-template">
  <div class="row">
    <div class="col-md-12">
      <div class="d-flex justify-content-between align-items-center mb-3">
        <h2>My Documentation</h2>
        <button id="new-document-btn" class="btn btn-primary">New Document</button>
      </div>
      <div id="documents-list"></div>
    </div>
  </div>
</script>
```

**What this creates**:
- Header with title and "New Document" button
- Container for document list items

### Document Item Template

```html
<script type="text/template" id="document-item-template">
  <div class="card mb-3">
    <div class="card-header d-flex justify-content-between align-items-center">
      <h5 class="mb-0"><%= title %></h5>
      <div>
        <button class="btn btn-sm btn-outline-primary edit-btn" data-id="<%= id %>">Edit</button>
        <button class="btn btn-sm btn-outline-danger delete-btn" data-id="<%= id %>">Delete</button>
      </div>
    </div>
    <div class="card-body">
      <p class="card-text"><%= content.substring(0, 200) %>...</p>
      <% if (images && images.length > 0) { %>
        <div class="mt-2">
          <small class="text-muted"><%= images.length %> image(s) attached</small>
        </div>
      <% } %>
      <small class="text-muted">Created: <%= new Date(created_at).toLocaleDateString() %></small>
    </div>
  </div>
</script>
```

**Template features**:
- `<%= title %>` - Outputs the document title
- `<%= content.substring(0, 200) %>...` - Shows first 200 characters
- `<% if (images && images.length > 0) { %>` - Conditional display for images
- `data-id="<%= id %>"` - Stores document ID in button for event handling

### Document Form Template

```html
<script type="text/template" id="document-form-template">
  <div class="row">
    <div class="col-md-12">
      <div class="d-flex justify-content-between align-items-center mb-3">
        <h2><%= id ? 'Edit Document' : 'New Document' %></h2>
        <button id="back-to-list-btn" class="btn btn-secondary">Back to List</button>
      </div>
      <form id="document-form">
        <!-- Form fields -->
      </form>
    </div>
  </div>
</script>
```

**Dynamic title**: Uses ternary operator to show "Edit Document" or "New Document" based on whether the document has an ID.

## CSS Styling

The `css/styles.css` file provides custom styling:

### Key Features:

1. **Responsive Design**: Works on mobile and desktop
2. **Card Hover Effects**: Cards lift slightly on hover
3. **Loading States**: Visual feedback during operations
4. **Image Thumbnails**: Consistent image display

### Important Classes:

```css
.loading {
  opacity: 0.6;
  pointer-events: none;
}
```

**Purpose**: Disables interaction and dims content during loading.

```css
.card:hover {
  box-shadow: 0 0.5rem 1rem rgba(0, 0, 0, 0.15);
}
```

**Purpose**: Adds visual feedback when hovering over document cards.

## Application Flow

Here's how the application works from start to finish:

### 1. Application Startup

1. Browser loads `index.html`
2. JavaScript libraries load (jQuery, Underscore, Backbone, CoffeeScript)
3. CoffeeScript files compile to JavaScript
4. `app.coffee` runs when DOM is ready
5. `AppRouter` is created and `Backbone.history.start()` is called
6. Router checks current URL and shows appropriate view

### 2. Viewing Documents

1. Router calls `showDocumentList()`
2. `DocumentListView` is created with `Documents` collection
3. View renders list template
4. Collection fetches data from API (`GET /api/v1/documents`)
5. For each document, `DocumentItemView` is created and rendered

### 3. Creating a New Document

1. User clicks "New Document" button
2. Event handler calls `createNewDocument()`
3. Router navigates to `#documents/new`
4. Router calls `showNewDocumentForm()`
5. New empty `Document` model is created
6. `DocumentFormView` renders with empty form

### 4. Saving a Document

1. User fills form and clicks "Save Document"
2. Form submit event triggers `saveDocument()`
3. Form data is extracted and set on model
4. Model validation runs
5. If valid, model saves to API (`POST /api/v1/documents`)
6. On success, user is redirected to document list

### 5. Editing a Document

1. User clicks "Edit" button on a document
2. Router navigates to `#documents/:id/edit`
3. Document is found in collection or fetched from API
4. `DocumentFormView` renders with populated form
5. Save process is same as creating, but uses `PUT` request

### 6. Deleting a Document

1. User clicks "Delete" button
2. Confirmation dialog appears
3. If confirmed, model's `destroy()` method is called
4. API request is made (`DELETE /api/v1/documents/:id`)
5. Model is removed from collection
6. View automatically removes itself from DOM

## How Data Flows

Understanding data flow is crucial for debugging and extending the application:

### From Server to View

```
API Response → Model → Collection → View → DOM
```

1. **API Response**: JSON data from Rails backend
2. **Model**: Backbone model parses and stores data
3. **Collection**: Contains multiple models, handles sorting
4. **View**: Renders data using templates
5. **DOM**: Final HTML displayed to user

### From User to Server

```
User Input → View → Model → Collection → API Request
```

1. **User Input**: Form submission, button clicks
2. **View**: Captures events, extracts form data
3. **Model**: Validates and stores data
4. **Collection**: Manages model relationships
5. **API Request**: AJAX call to Rails backend

### Event Flow

```
Model Change → View Re-render → DOM Update
```

1. When model data changes (from user input or server response)
2. Model triggers 'change' event
3. Views listening to model automatically re-render
4. DOM is updated with new data

## Router and Navigation

The router manages client-side navigation without page refreshes:

### Hash-based Routing

The application uses hash-based routing (`#documents/new`) instead of HTML5 pushState for simplicity.

**Benefits**:
- Works on any web server
- No server configuration needed
- Easy to bookmark and share URLs

### Route Parameters

```coffeescript
'documents/:id/edit': 'showEditDocumentForm'
```

The `:id` part is a parameter that gets passed to the handler function:

```coffeescript
showEditDocumentForm: (id) ->
  # id contains the actual document ID from the URL
```

### Navigation Methods

```coffeescript
# Navigate to a new route
@router.navigate 'documents/new', trigger: true

# Navigate without triggering the route handler
@router.navigate 'documents/new', trigger: false
```

**When to use `trigger: true`**: When you want to change the view
**When to use `trigger: false`**: When you just want to update the URL

## Event Handling

Backbone.js uses a powerful event system:

### DOM Events

```coffeescript
events:
  'click .edit-btn': 'editDocument'
  'submit #form': 'saveForm'
  'change input': 'validateInput'
```

**Format**: `'event selector': 'method'`

### Model Events

```coffeescript
@listenTo @model, 'change', @render
@listenTo @model, 'destroy', @remove
@listenTo @model, 'invalid', @showErrors
```

**Common model events**:
- `change`: Model attributes changed
- `destroy`: Model deleted
- `invalid`: Validation failed
- `sync`: Successful server communication
- `error`: Server error

### Collection Events

```coffeescript
@listenTo @collection, 'add', @addOne
@listenTo @collection, 'remove', @removeOne
@listenTo @collection, 'reset', @renderAll
```

**Common collection events**:
- `add`: Model added to collection
- `remove`: Model removed from collection
- `reset`: Collection completely replaced
- `sync`: Successful fetch from server

### Custom Events

You can also trigger custom events:

```coffeescript
# Trigger custom event
@trigger 'document:selected', document

# Listen for custom event
@listenTo someObject, 'document:selected', @onDocumentSelected
```

## AJAX and API Communication

All server communication happens through AJAX:

### Automatic AJAX Methods

Backbone provides automatic AJAX for common operations:

```coffeescript
# GET /api/v1/documents
collection.fetch()

# POST /api/v1/documents (for new models)
# PUT /api/v1/documents/123 (for existing models)
model.save()

# DELETE /api/v1/documents/123
model.destroy()
```

### Custom AJAX Handling

For file uploads, we override the save method:

```coffeescript
saveWithFiles: (attributes, options) ->
  formData = new FormData()
  formData.append('document[title]', @get('title'))
  formData.append('document[content]', @get('content'))

  # Add files
  fileInput = document.getElementById('images')
  if fileInput and fileInput.files.length > 0
    for file in fileInput.files
      formData.append('images[]', file)

  $.ajax
    url: if @isNew() then @urlRoot else "#{@urlRoot}/#{@id}"
    type: if @isNew() then 'POST' else 'PUT'
    data: formData
    processData: false
    contentType: false
    success: (response) => @set(response)
    error: (xhr) => console.error 'Save failed:', xhr
```

**Key points**:
- `FormData` handles file uploads
- `processData: false` prevents jQuery from processing the data
- `contentType: false` lets browser set proper content type for multipart forms

### Error Handling

```coffeescript
model.save null,
  success: (model, response) ->
    console.log 'Saved successfully!'
  error: (model, response) ->
    console.error 'Save failed:', response.responseJSON
```

Always provide both success and error callbacks for user feedback.

## Image Upload Functionality

The application supports uploading multiple images per document with the following features:

### Image Upload Process

1. **File Selection**: Use the file input in the document form to select multiple images
2. **Client-side Preview**: Selected images are previewed as thumbnails before upload
3. **FormData Upload**: Images are uploaded using FormData for multipart form submission
4. **Server Processing**: Rails Active Storage handles file processing and storage
5. **Display**: Images appear as thumbnails in the document list and full-size in edit forms

### Image Upload Implementation

```javascript
// Client-side file upload with FormData
saveWithFiles: function() {
  var formData = new FormData();
  formData.append('document[title]', this.model.get('title'));
  formData.append('document[content]', this.model.get('content'));

  // Add image files
  var fileInput = document.getElementById('images');
  for (var i = 0; i < fileInput.files.length; i++) {
    formData.append('images[]', fileInput.files[i]);
  }

  $.ajax({
    url: url,
    type: method,
    data: formData,
    processData: false,  // Don't process FormData
    contentType: false,  // Let browser set content type
    success: function(response) { /* handle success */ }
  });
}
```

### Image Display

Images are displayed in the document list as responsive thumbnails:

```html
<!-- Document item template with images -->
<% if (images && images.length > 0) { %>
  <div class="row">
    <% images.forEach(function(imageUrl, index) { %>
      <div class="col-md-3 mb-2">
        <img src="<%= imageUrl %>" class="img-thumbnail"
             alt="Document image <%= index + 1 %>"
             style="max-height: 150px; object-fit: cover;">
      </div>
    <% }); %>
  </div>
<% } %>
```

## Running the Application

### Step-by-Step Startup

1. **Start the Backend**:
   ```bash
   cd Backend
   rails server
   ```
   Backend runs on `http://localhost:3000`

2. **Start the Frontend**:
   ```bash
   cd Frontend
   python -m http.server 3001
   ```
   Frontend runs on `http://localhost:3001`

3. **Open Browser**: Navigate to `http://localhost:3001`

### What Happens on Page Load

1. Browser loads `index.html`
2. CSS loads and styles the page
3. JavaScript libraries load:
   - jQuery (DOM manipulation, AJAX)
   - Bootstrap (UI components)
   - Underscore (utility functions)
   - Backbone (MVC framework)
   - CoffeeScript compiler
4. CoffeeScript files compile to JavaScript
5. Application starts (`app.coffee`)
6. Router initializes and starts history
7. Default route shows document list
8. Document list fetches data from API
9. Individual document views render

### Network Requests

You can monitor network requests in browser developer tools:

1. **Initial page load**: `GET http://localhost:3001/`
2. **Fetch documents**: `GET http://localhost:3000/api/v1/documents`
3. **Create document**: `POST http://localhost:3000/api/v1/documents`
4. **Update document**: `PUT http://localhost:3000/api/v1/documents/123`
5. **Delete document**: `DELETE http://localhost:3000/api/v1/documents/123`

## Troubleshooting

### Common Issues

#### 1. CORS Errors

**Error**: `Access to fetch at 'http://localhost:3000' from origin 'http://localhost:3001' has been blocked by CORS policy`

**Solution**: Check that the backend CORS configuration allows requests from `localhost:3001`.

#### 2. CoffeeScript Not Compiling

**Error**: CoffeeScript files don't seem to run, console shows `CoffeeScript: undefined`

**Root Cause**: CoffeeScript CDN links can be unreliable or change over time.

**Solutions**:
1. **Check console for CoffeeScript library**: Look for `CoffeeScript: object` in debug output
2. **Try alternative CDN links**:
   ```html
   <!-- Option 1: UNPKG -->
   <script src="https://unpkg.com/coffeescript@2/lib/coffeescript-browser-compiler-legacy/coffeescript.js"></script>

   <!-- Option 2: Older version -->
   <script src="https://cdnjs.cloudflare.com/ajax/libs/coffeescript/1.12.7/coffee-script.min.js"></script>
   ```
3. **Fallback to JavaScript**: The project includes `js/app.js` as a working JavaScript version
4. **Local CoffeeScript**: Download and serve CoffeeScript compiler locally

**Current Status**: The app includes a JavaScript fallback (`js/app.js`) that provides identical functionality if CoffeeScript CDN fails.

#### 3. Templates Not Found

**Error**: `Cannot read property 'html' of undefined`

**Solution**: Check that template script tags have correct IDs:
```html
<script type="text/template" id="document-list-template">
```

#### 4. File Uploads Not Working

**Error**: Images don't upload or appear

**Solutions**:
- Check that backend accepts multipart/form-data
- Verify file input has `multiple` and `accept="image/*"` attributes
- Check browser console for AJAX errors

#### 5. Navigation Not Working

**Error**: URLs change but views don't update

**Solutions**:
- Check that `Backbone.history.start()` was called
- Verify route definitions match URL patterns
- Use `trigger: true` when navigating programmatically

#### 6. Views Not Displaying (White Screen)

**Error**: Form appears briefly then disappears, only navbar visible

**Root Cause**: Backbone `view.remove()` deletes the DOM element when views share the same `el`

**Solution**: Use proper cleanup without removing shared elements:
```javascript
cleanupCurrentView: function() {
  if (this.currentView) {
    // Don't call remove() as it deletes the DOM element
    this.currentView.stopListening();
    this.currentView.undelegateEvents();
    this.currentView = null;
  }
}
```

#### 7. Memory Leaks

**Symptoms**: Application gets slower over time

**Solutions**:
- Use proper view cleanup (see above)
- Use `@listenTo` instead of `model.on` for automatic cleanup
- Implement proper cleanup in router

### Debugging Tips

#### 1. Use Browser Console

```javascript
// Check if Backbone is loaded
console.log(Backbone.VERSION)

// Inspect current router
console.log(window.app.router)

// Check collection data
console.log(window.app.router.documents.toJSON())
```

#### 2. Enable Logging

Add logging to track application flow:

```coffeescript
console.log 'Navigating to:', fragment
console.log 'Model data:', @model.toJSON()
console.log 'Collection length:', @collection.length
```

#### 3. Check Network Tab

Monitor AJAX requests to ensure proper communication with backend.

#### 4. Backbone Events

Enable Backbone event logging:

```coffeescript
# Log all Backbone events
Backbone.Events.on 'all', (event) ->
  console.log 'Backbone event:', event
```

### Performance Considerations

1. **Template Compilation**: Templates are compiled once at startup, not on every render
2. **Event Delegation**: Backbone uses event delegation for better performance
3. **Memory Management**: Proper view cleanup prevents memory leaks
4. **AJAX Efficiency**: Collection fetch loads all documents at once

### Browser Compatibility

This application works in modern browsers that support:
- ES5 JavaScript
- CORS for cross-origin requests
- FormData for file uploads
- HTML5 file input

**Supported browsers**: Chrome 10+, Firefox 4+, Safari 6+, IE 10+

This frontend provides a complete single-page application for managing documents with a clean, responsive interface and robust error handling.

## 🎓 **Learning Outcomes**

By studying this application, you will understand:

### **Backbone.js Concepts**
- **MVC Architecture**: How models, views, and collections work together
- **Event-Driven Programming**: Using Backbone events for loose coupling
- **Client-side Routing**: Hash-based navigation with Backbone.Router
- **Template Rendering**: Using Underscore templates with dynamic data
- **Collection Management**: Sorting, filtering, and synchronizing data

### **JavaScript/CoffeeScript Patterns**
- **Class Inheritance**: Extending Backbone base classes
- **Closure Patterns**: Managing scope and context in callbacks
- **Async Programming**: Handling AJAX requests and promises
- **DOM Manipulation**: jQuery integration with Backbone views
- **Form Handling**: File uploads, validation, and user feedback

### **Full-Stack Integration**
- **REST API Communication**: CRUD operations with proper HTTP methods
- **File Upload Handling**: FormData, multipart forms, and Active Storage
- **CORS Configuration**: Cross-origin requests between frontend and backend
- **Error Handling**: Client and server-side error management
- **Real-time Updates**: Collection synchronization with server state

### **Production Considerations**
- **Memory Management**: Proper view cleanup and event unbinding
- **Performance**: Efficient DOM updates and template compilation
- **User Experience**: Loading states, validation feedback, and responsive design
- **Debugging**: Console logging and development tools usage

## 🏆 **Project Completion**

This documentation app demonstrates a complete, production-ready implementation of:
- **Backend**: Ruby on Rails API with PostgreSQL and Active Storage
- **Frontend**: Backbone.js SPA with Bootstrap UI and CoffeeScript patterns
- **Integration**: Full CRUD operations with image upload capabilities
- **Documentation**: Comprehensive guides for learning and maintenance

The application successfully bridges the gap between learning resources and real-world implementation, providing both working code and detailed explanations of every component and pattern used.