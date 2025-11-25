# require 'aws-sdk-core'
# require 'aws-sdk-ec2'
# require 'awesome_print'

# class AwsUtil

#   def ec2_object
#     # deployer user, has read-only access
#     Aws::EC2::Client.new(
#       credentials: Aws::Credentials.new(
#         '##########', '####################################'
#       ),
#       region: 'us-west-2'
#     )
#   end

#   def deployed_servers_private_names(role = "app")
#     ec2_object.describe_instances(
#       filters: [
#         { name: "tag:Role", values: [role]  },
#         { name: "tag:Environment", values: ['production']  },
#         { name: "tag:Client", values: ['chv_transvip']  },
#         { name: "instance-state-name", values: ['running']  }
#       ]
#     ).reservations
#      .flat_map{ |r| r.instances }
#      .map { |instance| instance.private_ip_address }
#   end

#   def print_dns_names(role = "app")
#     ap deployed_app_server_dns_names(role)
#   end
# end
