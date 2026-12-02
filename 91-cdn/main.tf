resource "aws_cloudfront_distribution" "alb_cdn" {
  enabled             = true
  
  origin {
    domain_name = "${var.project}-${var.environment}.${var.domain_name}"
    origin_id   = "${var.project}-${var.environment}.${var.domain_name}"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "https-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }
  ordered_cache_behavior {
    path_pattern     = "/images/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "${var.project}-${var.environment}.${var.domain_name}"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
    cache_policy_id = data.aws_cloudfront_cache_policy.caching_optimized.id
  }
  ordered_cache_behavior {
    path_pattern     = "/videos/*"
    allowed_methods  = ["GET", "HEAD", "OPTIONS"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "${var.project}-${var.environment}.${var.domain_name}"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
    compress               = true
    viewer_protocol_policy = "redirect-to-https"
    cache_policy_id = data.aws_cloudfront_cache_policy.caching_optimized.id
  }

  

  default_cache_behavior {
    
    target_origin_id       = "${var.project}-${var.environment}.${var.domain_name}"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    # Forward all headers/cookies/query strings & disable caching for dynamic apps
    cache_policy_id          = data.aws_cloudfront_cache_policy.caching_disabled.id
    
  }

  restrictions {
    geo_restriction {
      restriction_type = "whiteList"
      locations = ["IN", "US"]
    }
  }

  viewer_certificate {
    acm_certificate_arn      = data.aws_ssm_parameter.certificate_arn # Must be in us-east-1
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
  
}
resource "aws_route53_record" "cdn" {
  zone_id = var.zone_id
  name    = "${var.project}-cdn.${var.domain_name}"
  type    = "A"

  alias {
    name = aws_cloudfront_distribution.alb_cdn.domain_name
    zone_id = aws_cloudfront_distribution.alb_cdn.hosted_zone_id
    evaluate_target_health = true
  }

  allow_overwrite = true
  
}