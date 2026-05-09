require 'dotenv/load' unless ENV['AWS_LAMBDA_FUNCTION_NAME']
require 'twilio-ruby'
require 'openai'
require 'aws-sdk-dynamodb'

def lambda_handler(event:, context:)
  dynamodb = if ENV['AWS_LAMBDA_FUNCTION_NAME']
    Aws::DynamoDB::Client.new(
      region: ENV['AWS_REGION']
    )
  else
    Aws::DynamoDB::Client.new(
      region: ENV['AWS_REGION'],
      access_key_id: ENV['AWS_ACCESS_KEY_ID'],
      secret_access_key: ENV['AWS_SECRET_ACCESS_KEY']
    )
  end

  response = dynamodb.scan(
    table_name: 'numeros-projeto-espirita'
  )

  numbers = response.items.map { |item| item['number'] }

  client = OpenAI::Client.new(
    access_token: ENV['OPENAI_API_KEY']
  )

  response = client.chat(
    parameters: {
      model: "gpt-4.1-mini",
      messages: [
        {
          role: "system",
          content: "Você escreve reflexões espíritas curtas no estilo de Emmanuel, Chico Xavier e Andre Luiz."
        },
        {
          role: "user",
          content: "Pegue uma frase do autor espirital, adicione o autor no final"
        }
      ]
    }
  )

  body = response.dig("choices", 0, "message", "content")

  puts body

  account_sid = ENV['TWILIO_ACCOUNT_SID']
  auth_token = ENV['TWILIO_AUTH_TOKEN']
  @client = Twilio::REST::Client.new(account_sid, auth_token)

  numbers.each do |to|
    message = @client.messages.create(
      body: body,
      messaging_service_sid: 'MGb710d204b1cc31e07bcfe56f9ad19c37',
      to: to
    )
    puts message.sid
  end

end

unless ENV['AWS_LAMBDA_FUNCTION_NAME']
  lambda_handler(event: {}, context: {})
end