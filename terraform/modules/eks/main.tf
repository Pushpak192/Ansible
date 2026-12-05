resource "aws_iam_role" "cluster_role" {
  name               = "${var.cluster_name}-cluster_role"
  assume_role_policy = data.aws_iam_policy_document.eks_cluster_trust_policy.json #here we attached the document created by data 
  #source to use eks as trusted entity.
}
# we are using data source which generates or fetch the already present infrmation from aws without creting the aws resouerce.
data "aws_iam_policy_document" "eks_cluster_trust_policy" {
  #we are using aws_iam_poilicy_document basicaly it will generate only the json document which stating that eks can assume this 
  #role means trust ploicy document created we are not creating any thing with aws_iam_document we only can create document
  #of trust policy later we can attch to role that stating that this role as has eks as a trsuted intity.
  statement {
    effect = "Allow" #it define deny or allow

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"] #define trusted entity here
    }

    actions = ["sts:AssumeRole"]
  }


}

#now ou role is created with its trusted entity service. now we have to crearte the permission which can we apply to that role.
#use the data source
data "aws_iam_policy" "eks_cluster" {
  arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy" #WE creted the permissions with data source now this permission needs to 
  #attch to the role  
}
#using aws_iam_role_policy_attachment we can attch permission to role
resource "aws_iam_role_policy_attachment" "eks_cluster" {
  role       = aws_iam_role.cluster_role.name      # our role name
  policy_arn = data.aws_iam_policy.eks_cluster.arn #our permission policy refernce

}
#understand this properly
#aws_iam_role creates the role.
#aws_iam_policy data source retrieves the existing AWS-managed policy.
#aws_iam_role_policy_attachment associates that policy with the role.
