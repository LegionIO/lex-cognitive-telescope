# frozen_string_literal: true

require 'securerandom'

require_relative 'cognitive_telescope/version'
require_relative 'cognitive_telescope/helpers/constants'
require_relative 'cognitive_telescope/helpers/telescope'
require_relative 'cognitive_telescope/helpers/observation'
require_relative 'cognitive_telescope/helpers/observatory_engine'
require_relative 'cognitive_telescope/runners/cognitive_telescope'
require_relative 'cognitive_telescope/client'

module Legion
  module Extensions
    module CognitiveTelescope
      extend Legion::Extensions::Core if Legion::Extensions.const_defined? :Core
    end
  end
end
