// Main Application Entry Point (JavaScript version for testing)
// This is the starting point of our Backbone.js application

$(document).ready(function() {
  console.log('Documentation App starting...');

  // Debug: Check if app-container exists at startup
  console.log('App container exists at startup:', $('#app-container').length);
  console.log('Body content at startup:', $('body').html().substring(0, 200));

  // Configure AJAX setup
  $.ajaxSetup({
    beforeSend: function(xhr, settings) {
      xhr.setRequestHeader('Accept', 'application/json');
    }
  });

  // Document Model
  window.Document = Backbone.Model.extend({
    defaults: {
      title: '',
      content: '',
      images: []
    },
    urlRoot: 'http://localhost:3000/api/v1/documents',

    validate: function(attrs) {
      var errors = {};

      if (!attrs.title || attrs.title.trim().length === 0) {
        errors.title = 'Title is required';
      }

      if (!attrs.content || attrs.content.trim().length === 0) {
        errors.content = 'Content is required';
      }

      if (Object.keys(errors).length > 0) {
        return errors;
      }
    }
  });

  // Documents Collection
  window.Documents = Backbone.Collection.extend({
    model: Document,
    url: 'http://localhost:3000/api/v1/documents',

    comparator: function(document) {
      return -new Date(document.get('created_at')).getTime();
    }
  });

  // Document List View
  window.DocumentListView = Backbone.View.extend({
    el: '#app-container',
    template: _.template($('#document-list-template').html()),

    events: {
      'click #new-document-btn': 'createNewDocument'
    },

    initialize: function(options) {
      this.collection = options.collection;
      this.router = options.router;
      this.listenTo(this.collection, 'add remove reset sync', this.renderDocuments);
    },

    render: function() {
      var self = this;
      this.$el.html(this.template());

      this.collection.fetch({
        success: function() {
          self.renderDocuments();
        },
        error: function() {
          self.showError('Failed to load documents. Please try again.');
        }
      });

      return this;
    },

    renderDocuments: function() {
      var $documentsList = this.$('#documents-list');
      $documentsList.empty();

      if (this.collection.length === 0) {
        $documentsList.html(
          '<div class="text-center py-5">' +
            '<h4 class="text-muted">No documents yet</h4>' +
            '<p class="text-muted">Click "New Document" to get started!</p>' +
          '</div>'
        );
      } else {
        var self = this;
        this.collection.each(function(document) {
          var itemView = new DocumentItemView({
            model: document,
            router: self.router
          });
          $documentsList.append(itemView.render().el);
        });
      }
    },

    createNewDocument: function(e) {
      e.preventDefault();
      this.router.navigate('documents/new', {trigger: true});
    },

    showError: function(message) {
      var errorHtml = '<div class="alert alert-danger alert-dismissible fade show" role="alert">' +
        message +
        '<button type="button" class="btn-close" data-bs-dismiss="alert"></button>' +
        '</div>';
      this.$el.prepend(errorHtml);
    }
  });

  // Document Item View
  window.DocumentItemView = Backbone.View.extend({
    tagName: 'div',
    template: _.template($('#document-item-template').html()),

    events: {
      'click .edit-btn': 'editDocument',
      'click .delete-btn': 'deleteDocument'
    },

    initialize: function(options) {
      this.router = options.router;
      this.listenTo(this.model, 'change', this.render);
      this.listenTo(this.model, 'destroy', this.remove);
    },

    render: function() {
      var data = this.model.toJSON();
      this.$el.html(this.template(data));
      return this;
    },

    editDocument: function(e) {
      e.preventDefault();
      var documentId = $(e.currentTarget).data('id');
      this.router.navigate('documents/' + documentId + '/edit', {trigger: true});
    },

    deleteDocument: function(e) {
      e.preventDefault();
      var self = this;

      if (confirm('Are you sure you want to delete this document?')) {
        this.$el.addClass('loading');
        this.model.destroy({
          success: function() {
            console.log('Document deleted successfully!');
          },
          error: function() {
            self.$el.removeClass('loading');
            console.error('Failed to delete document');
          }
        });
      }
    }
  });

  // Document Form View
  window.DocumentFormView = Backbone.View.extend({
    el: '#app-container',
    template: _.template($('#document-form-template').html()),

    events: {
      'submit #document-form': 'saveDocument',
      'click #back-to-list-btn': 'backToList',
      'change #images': 'previewImages'
    },

    initialize: function(options) {
      this.model = options.model;
      this.router = options.router;
      this.listenTo(this.model, 'change', this.render);
      this.listenTo(this.model, 'invalid', this.showValidationErrors);

      // Debug element binding
      console.log('DocumentFormView initialized');
      console.log('Element selector in init:', this.el);
      console.log('Element found in init:', this.$el.length);
      console.log('App container exists:', $('#app-container').length);
    },

    render: function() {
      console.log('Rendering document form view');
      var data = this.model.toJSON();
      console.log('Form data:', data);

      // Ensure we have the right element
      if (!this.$el.length) {
        console.log('Element not found, manually setting...');
        this.setElement('#app-container');
        console.log('After manual set - Element exists:', this.$el.length);
      }

      try {
        var templateOutput = this.template(data);
        console.log('Template output length:', templateOutput.length);

        this.$el.html(templateOutput);
        console.log('Form template rendered successfully');

        // Check if the element exists and has content
        var content = this.$el.html();
        if (content) {
          console.log('Container content length:', content.length);
          console.log('First 100 chars:', content.substring(0, 100));
        } else {
          console.log('Container content is empty or undefined');
          console.log('Element exists:', this.$el.length);
          console.log('Element selector:', this.el);
        }
      } catch (error) {
        console.error('Error rendering form template:', error);
      }

      return this;
    },

    saveDocument: function(e) {
      e.preventDefault();
      var self = this;

      var formData = this.getFormData();
      this.model.set(formData);

      if (this.model.isValid()) {
        this.showLoading(true);

        // Check if there are files to upload
        var fileInput = document.getElementById('images');
        if (fileInput && fileInput.files.length > 0) {
          this.saveWithFiles();
        } else {
          // Regular save without files
          this.model.save(null, {
            success: function() {
              self.showLoading(false);
              self.showSuccess('Document saved successfully!');
              if (!self.router.documents.get(self.model.id)) {
                self.router.documents.add(self.model);
              }
              setTimeout(function() {
                self.router.navigate('', {trigger: true});
              }, 1500);
            },
            error: function(model, response) {
              self.showLoading(false);
              self.showError('Failed to save document. Please try again.');
              console.error('Save error:', response);
            }
          });
        }
      }
    },

    saveWithFiles: function() {
      var self = this;
      var formData = new FormData();

      // Add document attributes
      formData.append('document[title]', this.model.get('title'));
      formData.append('document[content]', this.model.get('content'));

      // Add image files
      var fileInput = document.getElementById('images');
      if (fileInput && fileInput.files.length > 0) {
        for (var i = 0; i < fileInput.files.length; i++) {
          formData.append('images[]', fileInput.files[i]);
        }
      }

      // Determine method and URL
      var method = this.model.isNew() ? 'POST' : 'PUT';
      var url = this.model.isNew() ? this.model.urlRoot : this.model.urlRoot + '/' + this.model.id;

      // Make AJAX request with FormData
      $.ajax({
        url: url,
        type: method,
        data: formData,
        processData: false,
        contentType: false,
        success: function(response) {
          self.model.set(response);
          self.showLoading(false);
          self.showSuccess('Document saved successfully!');
          if (!self.router.documents.get(self.model.id)) {
            self.router.documents.add(self.model);
          }
          setTimeout(function() {
            self.router.navigate('', {trigger: true});
          }, 1500);
        },
        error: function(xhr) {
          self.showLoading(false);
          self.showError('Failed to save document. Please try again.');
          console.error('Save with files error:', xhr);
        }
      });
    },

    getFormData: function() {
      return {
        title: this.$('#title').val().trim(),
        content: this.$('#content').val().trim()
      };
    },

    backToList: function(e) {
      e.preventDefault();
      this.router.navigate('', {trigger: true});
    },

    previewImages: function(e) {
      var files = e.target.files;
      if (files.length === 0) return;

      if (!this.$('#image-preview').length) {
        this.$('#images').after('<div id="image-preview" class="mt-3"></div>');
      }

      var $preview = this.$('#image-preview');
      $preview.empty();
      $preview.append('<label class="form-label">Image Preview:</label><div class="row" id="preview-images"></div>');

      for (var i = 0; i < files.length; i++) {
        var file = files[i];
        if (file.type.startsWith('image/')) {
          var reader = new FileReader();
          reader.onload = (function(f) {
            return function(event) {
              $('#preview-images').append(
                '<div class="col-md-3 mb-2">' +
                  '<img src="' + event.target.result + '" class="img-thumbnail" alt="Preview">' +
                  '<small class="d-block text-muted text-center mt-1">' + f.name + '</small>' +
                '</div>'
              );
            };
          })(file);
          reader.readAsDataURL(file);
        }
      }
    },

    showLoading: function(isLoading) {
      var $submitBtn = this.$('button[type="submit"]');
      if (isLoading) {
        $submitBtn.prop('disabled', true).text('Saving...');
        this.$el.addClass('loading');
      } else {
        $submitBtn.prop('disabled', false).text('Save Document');
        this.$el.removeClass('loading');
      }
    },

    showValidationErrors: function(model, errors) {
      this.clearErrors();
      for (var field in errors) {
        var $field = this.$('#' + field);
        $field.addClass('is-invalid');
        $field.after('<div class="invalid-feedback">' + errors[field] + '</div>');
      }
    },

    clearErrors: function() {
      this.$('.is-invalid').removeClass('is-invalid');
      this.$('.invalid-feedback').remove();
    },

    showSuccess: function(message) {
      this.$el.prepend(
        '<div class="alert alert-success alert-dismissible fade show" role="alert">' +
          message +
          '<button type="button" class="btn-close" data-bs-dismiss="alert"></button>' +
        '</div>'
      );
    },

    showError: function(message) {
      this.$el.prepend(
        '<div class="alert alert-danger alert-dismissible fade show" role="alert">' +
          message +
          '<button type="button" class="btn-close" data-bs-dismiss="alert"></button>' +
        '</div>'
      );
    }
  });

  // App Router
  window.AppRouter = Backbone.Router.extend({
    routes: {
      '': 'showDocumentList',
      'documents': 'showDocumentList',
      'documents/new': 'showNewDocumentForm',
      'documents/:id/edit': 'showEditDocumentForm'
    },

    initialize: function() {
      this.documents = new Documents();
    },

    showDocumentList: function() {
      console.log('Navigating to document list');
      console.log('App container exists before cleanup:', $('#app-container').length);

      this.cleanupCurrentView();

      console.log('App container exists after cleanup:', $('#app-container').length);

      this.currentView = new DocumentListView({
        collection: this.documents,
        router: this
      });
      this.currentView.render();

      // Force refresh the collection to get latest documents
      this.documents.fetch();
    },

    showNewDocumentForm: function() {
      console.log('Navigating to new document form');
      this.cleanupCurrentView();

      var newDocument = new Document();
      this.currentView = new DocumentFormView({
        model: newDocument,
        router: this
      });
      this.currentView.render();
    },

    showEditDocumentForm: function(id) {
      console.log('Navigating to edit document form for ID:', id);
      this.cleanupCurrentView();

      var document = this.documents.get(id);
      if (document) {
        this.showDocumentForm(document);
      } else {
        var self = this;
        document = new Document({id: id});
        document.fetch({
          success: function() {
            self.showDocumentForm(document);
          },
          error: function() {
            self.showError('Document not found or failed to load.');
            self.navigate('', {trigger: true});
          }
        });
      }
    },

    showDocumentForm: function(document) {
      this.currentView = new DocumentFormView({
        model: document,
        router: this
      });
      this.currentView.render();
    },

    showError: function(message) {
      $('#app-container').html(
        '<div class="alert alert-danger alert-dismissible fade show" role="alert">' +
          message +
          '<button type="button" class="btn-close" data-bs-dismiss="alert"></button>' +
        '</div>'
      );
    },

    cleanupCurrentView: function() {
      if (this.currentView) {
        console.log('Cleaning up current view');
        console.log('App container exists before view.remove():', $('#app-container').length);

        // Don't call remove() as it deletes the DOM element
        // Instead just clear the content and stop listening
        this.currentView.stopListening();
        this.currentView.undelegateEvents();

        console.log('App container exists after cleanup:', $('#app-container').length);
        this.currentView = null;
      }
    }
  });

  // Initialize the app
  window.app = {
    router: new AppRouter()
  };

  // Start Backbone history
  Backbone.history.start();

  console.log('Documentation App initialized successfully!');
});