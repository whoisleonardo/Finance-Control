package com.FinanceControl.FinanceControl.service;

import com.FinanceControl.FinanceControl.dto.auth.*;

public interface AuthService {
    AuthResponse register(RegisterRequest request);
    AuthResponse login(LoginRequest request);
    AuthResponse refresh(RefreshRequest request);
    void logout(String accessToken, String refreshToken);
}
