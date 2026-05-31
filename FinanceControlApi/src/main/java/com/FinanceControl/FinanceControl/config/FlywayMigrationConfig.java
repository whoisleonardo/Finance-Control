package com.FinanceControl.FinanceControl.config;

import org.flywaydb.core.Flyway;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.config.BeanDefinition;
import org.springframework.beans.factory.config.BeanFactoryPostProcessor;
import org.springframework.beans.factory.config.ConfigurableListableBeanFactory;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import javax.sql.DataSource;

@Configuration
public class FlywayMigrationConfig {

    @Bean("flywayMigrator")
    public Flyway flyway(DataSource dataSource) {
        Flyway flyway = Flyway.configure()
                .dataSource(dataSource)
                .locations("classpath:db/migration")
                .outOfOrder(true)
                .load();
        flyway.migrate();
        return flyway;
    }

    @Bean
    public static BeanFactoryPostProcessor flywayDependencyPostProcessor() {
        return new BeanFactoryPostProcessor() {
            @Override
            public void postProcessBeanFactory(ConfigurableListableBeanFactory bf) throws BeansException {
                if (bf.containsBeanDefinition("entityManagerFactory")) {
                    BeanDefinition bd = bf.getBeanDefinition("entityManagerFactory");
                    String[] existing = bd.getDependsOn();
                    if (existing == null) {
                        bd.setDependsOn("flywayMigrator");
                    } else {
                        String[] updated = new String[existing.length + 1];
                        System.arraycopy(existing, 0, updated, 0, existing.length);
                        updated[existing.length] = "flywayMigrator";
                        bd.setDependsOn(updated);
                    }
                }
            }
        };
    }
}
