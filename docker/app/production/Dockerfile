FROM ruby:3.1.1-slim
RUN apt-get update -qq && apt-get install -y libpq-dev postgresql-client git-core curl wget tar zlib1g-dev libssl-dev libreadline-dev libyaml-dev nodejs build-essential
RUN apt-get install -y libc6-dev
RUN wget http://www.freetds.org/files/stable/freetds-1.1.24.tar.gz
RUN tar -xzf freetds-1.1.24.tar.gz
RUN cd freetds-1.1.24 && ./configure --prefix=/usr/local --with-tdsver=7.3 && make && make install
RUN cd ~

RUN apt-get install -y unixodbc-dev

RUN apt install -y npm
RUN npm install -g yarn

# Point Bundler at /gems. This will cause Bundler to re-use gems that have already been installed on the gems volume
ENV BUNDLE_PATH /gems
ENV BUNDLE_HOME /gems

# Increase how many threads Bundler uses when installing. Optional!
ENV BUNDLE_JOBS 4

# How many times Bundler will retry a gem download. Optional!
ENV BUNDLE_RETRY 3

# Where Rubygems will look for gems, similar to BUNDLE_ equivalents.
ENV GEM_HOME /gems
ENV GEM_PATH /gems

ENV NODE_PATH /app/node_modules

# Add /gems/bin to the path so any installed gem binaries are runnable from bash.
ENV PATH /gems/bin:$PATH
# Add /app/node_modules to the path so any installed package binaries are runnable from bash.
ENV PATH /app/node_modules/.bin:$PATH

ENV RAILS_ROOT /chv_transvip
RUN mkdir $RAILS_ROOT
WORKDIR $RAILS_ROOT

ENV RAILS_ENV=production
ENV RACK_ENV=production

COPY Gemfile ./
COPY package.json ./
COPY webpack.config.js ./
COPY tailwind.config.js ./

RUN bundle install --jobs 5 --retry 5
RUN yarn install --check-files
COPY . $RAILS_ROOT
RUN yarn build
RUN yarn build:css

# Add a script to be executed every time the container starts.
COPY docker/app/production/entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]
EXPOSE 3003

CMD ["bash"]
