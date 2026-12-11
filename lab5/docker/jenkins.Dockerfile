FROM jenkins/jenkins:lts-jdk21
USER root
RUN apt-get update && apt-get install -y --no-install-recommends python3 python3-venv openssh-client curl \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /opt/ansible \
    && /opt/ansible/bin/pip install --no-cache-dir ansible-core==2.19.3
ENV PATH="/opt/ansible/bin:${PATH}"
USER jenkins
RUN jenkins-plugin-cli --plugins workflow-aggregator git credentials-binding ssh-credentials junit allure-jenkins-plugin
