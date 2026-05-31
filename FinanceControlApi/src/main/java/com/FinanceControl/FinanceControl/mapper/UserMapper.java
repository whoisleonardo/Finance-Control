package com.FinanceControl.FinanceControl.mapper;

import com.FinanceControl.FinanceControl.domain.entity.UserProfile;
import com.FinanceControl.FinanceControl.dto.auth.AuthResponse;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface UserMapper {
    AuthResponse toDto(UserProfile user);
}
