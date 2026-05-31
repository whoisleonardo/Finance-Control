package com.FinanceControl.FinanceControl;

import com.FinanceControl.FinanceControl.domain.enums.BudgetBucket;
import com.FinanceControl.FinanceControl.domain.enums.TransactionKind;
import com.FinanceControl.FinanceControl.dto.transaction.TransactionResponse;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.json.JsonTest;
import org.springframework.boot.test.json.JacksonTester;

import java.math.BigDecimal;
import java.time.OffsetDateTime;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@JsonTest
class TransactionResponseSerializationTest {

    @Autowired
    private JacksonTester<TransactionResponse> json;

    @Test
    void chavesBatemComOContratoIOS() throws Exception {
        TransactionResponse dto = new TransactionResponse();
        dto.setId(UUID.randomUUID());
        dto.setTitle("Mercado");
        dto.setAmount(new BigDecimal("150.00"));
        dto.setKind(TransactionKind.EXPENSE);
        dto.setBucket(BudgetBucket.NEEDS);
        dto.setCategoryId(UUID.randomUUID());
        dto.setAccountId(UUID.randomUUID());
        dto.setDate(OffsetDateTime.now());
        dto.setPaid(true);
        dto.setRecurring(false);
        dto.setCreatedAt(OffsetDateTime.now());
        dto.setUpdatedAt(OffsetDateTime.now());

        var content = this.json.write(dto);

        // Chaves booleanas — devem ser "isPaid"/"isRecurring", não "paid"/"recurring"
        assertThat(content).hasJsonPath("$.isPaid");
        assertThat(content).hasJsonPath("$.isRecurring");
        assertThat(content).doesNotHaveJsonPath("$.paid");
        assertThat(content).doesNotHaveJsonPath("$.recurring");

        // Enums em minúsculo — contrato iOS
        assertThat(content).extractingJsonPathStringValue("$.kind").isEqualTo("expense");
        assertThat(content).extractingJsonPathStringValue("$.bucket").isEqualTo("needs");

        // Valores booleanos corretos
        assertThat(content).extractingJsonPathBooleanValue("$.isPaid").isTrue();
        assertThat(content).extractingJsonPathBooleanValue("$.isRecurring").isFalse();
    }
}
