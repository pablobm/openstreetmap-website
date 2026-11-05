# frozen_string_literal: true

module Devise
  module Strategies
    class OsmAuthenticatable < DatabaseAuthenticatable
      private

      include SafeReferer

      def params
        { :user => request.params.slice(:username, :password) }
      end

      def validate(user)
        referer = safe_referer(params[:referer])

        if user&.password_expired?
          fail!(:password_expired)
          false
        elsif super
          if user.pending?
            fail!(
              :code => :unconfirmed,
              :username => user.display_name,
              #:referer => referer
            )
            false
          elsif user.suspended?
            fail!(
              :code => :user_suspended,
              :username => user.display_name,
              :referer => referer
            )
            false
          else
            true
          end
        end
      end
    end
  end
end

Warden::Strategies.add(:osm_authenticatable, Devise::Strategies::OsmAuthenticatable)
