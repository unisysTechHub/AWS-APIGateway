locals {
  passthrough_template = <<EOT
$input.json('$')
EOT

  transform_template = <<EOT
## Transform userDetails to backend expected shape
#set($in = $input.json('$'))
{ "userId": "$util.escapeJavaScript($in.userId)" }
EOT
}


locals {
  passthrough_response_template = <<EOT
$input.json('$')
EOT

  transform_response_template = <<EOT
## Example: transform backend response to API response
#set($out = $input.json('$'))
{
  "beneficiary": {
    "userId": "$util.escapeJavaScript($out.userId)"
  }
}
EOT
}


locals {
  add_beneficiary_passthrough = <<EOT
## Pass-through request body when request model == integration model
$input.json('$')
EOT

  add_beneficiary_transform = <<EOT
## Example transform: map client request model to integration backend expected JSON
## Adjust field names as required by backend
#set($body = $input.json('$'))
{
  "userId" : "$util.escapeJavaScript($body.userId)",
  "accountNumber" : $body.accountNumber,
  "bankName" : "$util.escapeJavaScript($body.bankName)",
  "beneficiaryName" : "$util.escapeJavaScript($body.beneficiaryName)",
  "accountType" : "$util.escapeJavaScript($body.accountType)",
  "transferType" : "$util.escapeJavaScript($body.transferType)",
  "phoneNumber" : "$util.escapeJavaScript($body.phoneNumber)",
  "email" : "$util.escapeJavaScript($body.email)"
}
EOT
}

