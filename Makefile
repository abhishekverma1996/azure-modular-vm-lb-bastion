# Local workflow (no remote state). CI uses the GitHub Actions workflows instead.
ARGS ?=

init:
	terraform init $(ARGS)

plan: init
	terraform plan -out=tfplan $(ARGS)

apply: init
	terraform apply -auto-approve tfplan $(ARGS)

destroy:
	terraform destroy -auto-approve $(ARGS)

fmt:
	terraform fmt -recursive

.PHONY: init plan apply destroy fmt
