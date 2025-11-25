# CHV transport

Software to accomplish the need of register request of calling transport for working people in order to get them go from A to B

---
## Description

This rails project contains:
- Ruby latest version
- Rails latest version
- Devise (default user with email created)
- Tailwind CSS
- Webpacker
- All JS and CSS tools implemented
- Base routes
- Admin namespace
- Base layout structure
- Slim markup instead of Erb

---
## Installation

Make sure to have all the necessary stuff to start building this up.

### Pre Requisites
- Ruby 3.1.1
- Rails 7.0.2.2
- Bundler >= 2.14
- Postgresql >= 9.5 (pg_cli and pg gem >= 0.18)

```bash
bundle install
rake db:create
rake db:migrate
yarn install
```
#### OR using docker
```bash
cp .env-copy .env
docker-compose build --force-rm --no-cache
docker-compose run app bundle install
docker-compose run app yarn
docker-compose run app yarn build
docker-compose run app yarn build:css
docker-compose run app bundle exec rails db:create
docker-compose run app bundle exec rails db:migrate
```

---
## Usage

```bash
rails s (-p port) (-b ip)
```
#### OR using docker
```bash
docker-compose up
```

---
## Deployment
### Staging
Step 1
```bash
git checkout master
git fetch origin
git checkout staging
git rebase <my-current-working-branch>
git push origin staging
```
Step 2
```bash
eval `ssh-agent -s`
ssh-add
ssh-copy-id 
cap <env(staging|production)> deploy
```
In the restart puma task, it will prompt for deploy user's password. Since it's not posible to do so, just skip and terminate the deployment process with CTRL+C and do it manually through the server itself.

Step 3 (provisory)
```bash
ssh deploy@<server-ip>
sudo systemctl restart <process_name (staging: puma_chv_transvip_staging)>
```


### [TO-DO] production
---
## Contributing

Pull requests are welcome. For major changes, please open an issue first to discuss what you would like to change.

Please make sure to update tests as appropriate.

All Pull Request must be made against 'stable' branch

---
## License

Copyright [CC](https://github.com/datart-team/inmobi_lab/blob/master/LICENSE)

---
## Credits

### Business concept

[Nicolás Barrios](https://github.com/datart-team/)

### Software arquitecture concept

[Zetahawke](https://www.github.com/zetahawke/)

### Other contributions

[mateforlife](https://github.com/mateforlife)
[estebandeveloper](https://github.com/estebandeveloper)
[Handlezz](https://www.github.com/handlezz/)
