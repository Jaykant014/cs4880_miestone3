# Milestone 3

## Feedback

Overall the assignment was well-structured and gave a good hands-on introduction to using Ansible with AWS. A few observations:

- The combination of Terraform for infrastructure provisioning and Ansible for configuration management worked well together. The dynamic inventory plugins (`amazon.aws.aws_ec2` and `amazon.aws.aws_rds`) made it straightforward to target the correct hosts without manually managing inventory files.
- Dearmoring the GPG key and adding the NodeSource repository was a useful exercise in understanding how apt manages third-party package sources securely.
- Using `throttle: 1` for the Ghost install task was a good pattern to learn for avoiding race conditions when multiple instances share a database.
- One potential point of confusion is that `ghost install` creates an nginx site config named after the ALB DNS name, so if the ALB is recreated the config filename changes and the `creates` idempotency guard would not prevent a re-run. Documenting this caveat (or handling it with a more robust check) would be helpful for students.
- The `group_vars/web.yml` stores database credentials in plaintext. Using Ansible Vault for secrets management would be a good improvement to mention in the instructions.
