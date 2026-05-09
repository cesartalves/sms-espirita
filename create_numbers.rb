require 'aws-sdk-dynamodb'
require 'dotenv/load'

dynamodb = Aws::DynamoDB::Client.new(
  region: ENV['AWS_REGION'],
  access_key_id: ENV['AWS_ACCESS_KEY_ID'],
  secret_access_key: ENV['AWS_SECRET_ACCESS_KEY']
)

def save_number(dynamodb, phone)
  dynamodb.put_item(
    table_name: 'numeros-projeto-espirita',
    item: {
      'number' => phone
    }
  )

  puts "Saved #{phone}"
end
