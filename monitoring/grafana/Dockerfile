FROM grafana/grafana:10.4.1

COPY datasources.yml /etc/grafana/provisioning/datasources/datasources.yml
COPY dashboards.yml /etc/grafana/provisioning/dashboards/dashboards.yml
COPY dashboard.json /var/lib/grafana/dashboards/admin-proyectos.json

EXPOSE 3000
