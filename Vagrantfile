Vagrant.configure("2") do |config|

  config.vm.define "control" do |control|
    control.vm.box = "eurolinux-vagrant/centos-stream-9"
    control.vm.network "private_network", ip: "192.168.10.16"
    control.vm.hostname = "control"
    control.vm.provider "virtualbox" do |vb|
      vb.memory = "1024"
    end
  end

  config.vm.define "web01" do |web01|
    web01.vm.box = "eurolinux-vagrant/centos-stream-9"
    web01.vm.network "private_network", ip: "192.168.10.17"
    web01.vm.hostname = "web01"
    web01.vm.provider "virtualbox" do |vb|
      vb.memory = "1024"
    end
  end

  config.vm.define "web02" do |web02|
    web02.vm.box = "ubuntu/bionic64"
    web02.vm.network "private_network", ip: "192.168.10.18"
    web02.vm.hostname = "web02"
    web02.vm.provider "virtualbox" do |vb|
      vb.memory = "1024"
    end
    # Ubuntu: uključi password login (za ssh-copy-id)
    web02.vm.provision "shell", inline: <<-SHELL
      sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
      systemctl reload ssh
    SHELL
  end

  # Na svim mašinama: /etc/hosts
  config.vm.provision "shell", inline: <<-SHELL
    grep -q "web01" /etc/hosts || cat >> /etc/hosts <<EOF
192.168.10.16 control
192.168.10.17 web01
192.168.10.18 web02
EOF
  SHELL

end
