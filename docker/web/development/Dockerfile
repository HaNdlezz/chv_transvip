# Base image
FROM nginx
RUN apt-get update -qq && apt-get -y install apache2-utils
ENV ROOT_PATH /
WORKDIR $ROOT_PATH
RUN mkdir log
RUN mkdir /etc/nginx/sites-enabled
COPY docker/web/development/nginx.conf /tmp/docker.nginx 
RUN envsubst '$ROOT_PATH' < /tmp/docker.nginx > /etc/nginx/sites-enabled/default
EXPOSE 80
CMD [ "nginx", "-g", "daemon off;" ]