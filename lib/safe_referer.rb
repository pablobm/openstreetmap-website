# frozen_string_literal: true

module SafeReferer
  def safe_referer(referer)
    return nil if referer.blank?

    begin
      referer = URI.parse(referer)

      if %w[http https].include?(referer.scheme)
        referer.scheme = nil
        referer.host = nil
        referer.port = nil
      elsif referer.scheme || referer.host || referer.port
        referer = nil
      end

      referer = nil if referer&.path&.first != "/" || referer&.path&.start_with?("//")
    rescue URI::InvalidURIError
      referer = nil
    end

    referer&.to_s
  end
end
