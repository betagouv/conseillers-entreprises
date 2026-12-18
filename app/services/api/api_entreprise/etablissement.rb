module Api::ApiEntreprise::Etablissement
  class Base < Api::ApiEntreprise::Base
    def severity
      :major
    end
  end

  class Request < Api::ApiEntreprise::Request
    private

    def version
      @version ||= 'v4'
    end

    # /v4/insee/sirene/etablissements
    def url_key
      @url_key ||= "insee/sirene/etablissements/"
    end
  end

  class Responder < Api::ApiEntreprise::Responder
    def format_data
      return {
        etablissement: @http_request.data["data"].merge(@http_request.data["meta"]),
        links: @http_request.data["links"],
        meta: @http_request.data["meta"]
      }
    end
  end
end
