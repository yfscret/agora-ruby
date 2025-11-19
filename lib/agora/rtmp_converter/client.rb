require 'httparty'
require 'json'

module Agora
  module RtmpConverter
    class Client
      include HTTParty
      # base_uri 通过 Agora.config.base_url 设置

      def initialize
        @config = Agora.config # 使用 Agora.config 获取配置实例
        unless @config && @config.app_id && @config.customer_key && @config.customer_secret
          raise Agora::Errors::ConfigurationError, "声网 App ID, Customer ID, 和 Customer Certificate 必须配置。"
        end

        self.class.base_uri @config.base_url # 设置 base_uri

        @app_id = @config.app_id
        @customer_key = @config.customer_key
        @customer_secret = @config.customer_secret
      end

      def create(body = {})
        path = "/cn/v1/projects/#{@app_id}/rtmp-converters"
        headers = {
          'Authorization' => basic_auth_header,
          'Content-Type' => 'application/json'
        }
        # 注意：HTTParty 的 post/get 方法是类方法
        handle_response(self.class.post(path, body: body.to_json, headers: headers))
      end
      
      def destroy(converter_id)
        path = "/cn/v1/projects/#{@app_id}/rtmp-converters/#{converter_id}"
        headers = {
          'Authorization' => basic_auth_header,
          'Content-Type' => 'application/json'
        }
        # 注意：HTTParty 的 post/get 方法是类方法
        handle_response(self.class.delete(path, headers: headers))
      end

      def update(converter_id, body = {})
        path = "/cn/v1/projects/#{@app_id}/rtmp-converters/#{converter_id}"
        headers = {
          'Authorization' => basic_auth_header,
          'Content-Type' => 'application/json'
        }
        # 注意：HTTParty 的 post/get 方法是类方法
        handle_response(self.class.patch(path, body: body.to_json, headers: headers))
      end

      def get(converter_id)
        path = "/cn/v1/projects/#{@app_id}/rtmp-converters/#{converter_id}"
        headers = {
          'Authorization' => basic_auth_header,
          'Content-Type' => 'application/json'
        }
        # 注意：HTTParty 的 post/get 方法是类方法
        handle_response(self.class.get(path, headers: headers))
      end

      def query_all
        path = "/cn/v1/projects/#{@app_id}/rtmp-converters"
        headers = {
          'Authorization' => basic_auth_header,
          'Content-Type' => 'application/json'
        }
        # 注意：HTTParty 的 post/get 方法是类方法
        handle_response(self.class.get(path, headers: headers))
      end

      def query_channel(cname)
        path = "/cn/v1/projects/#{@app_id}/rtmp-converters/channels/#{cname}/rtmp-converters"
        headers = {
          'Authorization' => basic_auth_header,
          'Content-Type' => 'application/json'
        }
        # 注意：HTTParty 的 post/get 方法是类方法
        handle_response(self.class.get(path, headers: headers))
      end

      def query_ncs_ip(uid)
        path = "v1/ncs/ip"
        headers = {
          'Authorization' => basic_auth_header,
          'Content-Type' => 'application/json'
        }
        # 注意：HTTParty 的 post/get 方法是类方法
        handle_response(self.class.get(path, headers: headers))
      end
      private

      def basic_auth_header
        "Basic " + Base64.strict_encode64("#{@customer_key}:#{@customer_secret}")
      end

      def handle_response(response)
        if response.success?
          response.parsed_response
        else
          error_message = "声网 API 错误: #{response.code}"
          parsed_body = response.parsed_response
          if parsed_body.is_a?(Hash)
            reason = parsed_body['reason']
            message = parsed_body['message']
            error_message += " - 原因: #{reason}" if reason
            error_message += " - 信息: #{message}" if message && message != reason # 避免重复信息
          end
          raise Agora::Errors::APIError.new(error_message, response)
        end
      end
    end
  end
end
