# unb-libraries/docker-nginx  [![](https://github.com/unb-libraries/docker-nginx/workflows/build-test-deploy/badge.svg?branch=3.18.x)](https://github.com/unb-libraries/docker-nginx/actions?query=workflow%3Abuild-test-deploy) [![GitHub license](https://img.shields.io/github/license/unb-libraries/docker-nginx)](https://github.com/unb-libraries/lib.unb.ca/blob/prod/LICENSE) ![GitHub repo size](https://img.shields.io/github/repo-size/unb-libraries/docker-nginx?label=lean%20repo%20size)
A lightweight extensible nginx docker image, suitable for development or production deployments.

## Usage
This image offers relatively no useful functionality on its own, but serves well as the base of other images. For an example how we extend this image, please see [unb-libraries/docker-nginx-php](https://github.com/unb-libraries/docker-nginx-php).

## Running behind a reverse proxy
Behind a reverse proxy, nginx sees the proxy's address as the client. Two environment variables restore the client address in `$remote_addr`, the access and error logs, `allow`/`deny` rules and the `REMOTE_ADDR` passed to FastCGI:

| Variable | Default | Purpose |
|----------|---------|---------|
| `NGINX_REAL_IP_FROM` | empty | Proxies nginx trusts: addresses or CIDR ranges, separated by spaces or commas. Empty leaves nginx using the connection's address. |
| `NGINX_REAL_IP_HEADER` | `X-Forwarded-For` | Request header that carries the client address. nginx takes the last address in it. |

List only proxies that append the address they received the connection from to the header. A listed address that forwards the header unchanged lets any client choose its own address.

## Branches/Tags
The only currently maintained branches are:

|               Tag                  | Nginx | Alpine |
|:----------------------------------:|-------|--------|
| ghcr.io/unb-libraries/nginx:3.17.x | 1.22  | 3.17   |
| ghcr.io/unb-libraries/nginx:3.18.x | 1.24  | 3.18   |

Other branches may exist for legacy purposes, but should not be used.

## Author / Contributors
This application was created at [![UNB Libraries](https://github.com/unb-libraries/assets/raw/master/unblibbadge.png "UNB Libraries")](https://lib.unb.ca) by the following humans:

<a href="https://github.com/JacobSanford"><img src="https://avatars.githubusercontent.com/u/244894?v=3" title="Jacob Sanford" width="128" height="128"></a>

## License
- As part of our 'open' ethos, UNB Libraries licenses its applications and workflows to be freely available to all whenever possible.
- Consequently, the contents of this repository [unb-libraries/docker-nginx] are licensed under the [MIT License](http://opensource.org/licenses/mit-license.html). This license explicitly excludes:
  - Any website content, which remains the exclusive property of its author(s).
  - The UNB logo and any of the associated suite of visual identity assets, which remains the exclusive property of the University of New Brunswick.
