package com.FinanceControl.FinanceControl.security;

import com.FinanceControl.FinanceControl.domain.entity.UserProfile;
import com.FinanceControl.FinanceControl.domain.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class UserDetailsServiceImpl implements UserDetailsService {
    private final UserRepository userRepository;

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        UserProfile user = userRepository.findByEmailAndDeletedAtIsNull(username)
            .orElseThrow(() -> new UsernameNotFoundException("User not found: " + username));
        return CustomUserDetails.builder()
            .id(user.getId())
            .email(user.getEmail())
            .password(user.getPasswordHash())
            .build();
    }
}
