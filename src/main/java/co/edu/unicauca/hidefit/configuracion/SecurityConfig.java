package co.edu.unicauca.hidefit.configuracion;
import co.edu.unicauca.hidefit.repositorio.HideFitRepository;
import co.edu.unicauca.hidefit.modelo.UsuarioCuenta;

import java.util.Map;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;

@Configuration
public class SecurityConfig {
 @Bean PasswordEncoder passwordEncoder(){ return new BCryptPasswordEncoder(); }
 @Bean UserDetailsService userDetailsService(HideFitRepository repo){
  return username -> {
   var rows=repo.credenciales(username);
   if(rows.isEmpty()) throw new UsernameNotFoundException("Credenciales invalidas");
   Map<String,Object> r=rows.get(0);
   UsuarioCuenta usuario = new UsuarioCuenta(
      String.valueOf(r.get("CORREO")),
      String.valueOf(r.get("PASSWORD_HASH")),
      String.valueOf(r.get("ESTADO")),
      String.valueOf(r.get("ROL")));
   if("SIN_ROL".equals(usuario.rol())) throw new UsernameNotFoundException("Sin rol asignado");
   return User.withUsername(usuario.correo())
      .password(usuario.passwordHash())
      .authorities("ROLE_"+usuario.rol())
      .disabled(!"ACTIVO".equals(usuario.estado()))
      .build();
  };
 }
 @Bean SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
  return http.authorizeHttpRequests(a -> a
    .requestMatchers("/login","/registro","/css/**","/img/**","/js/**","/favicon.ico").permitAll()
    .requestMatchers("/admin/**").hasRole("ADMINISTRADOR")
    .requestMatchers("/vendedor/**").hasRole("VENDEDOR")
    .requestMatchers("/cliente/**").hasRole("CLIENTE")
    .anyRequest().authenticated())
   .formLogin(f -> f.loginPage("/login").loginProcessingUrl("/login").defaultSuccessUrl("/dashboard",true).permitAll())
   .logout(l -> l.logoutUrl("/logout").logoutSuccessUrl("/login?logout").permitAll())
   .build(); // CSRF activo por defecto: Thymeleaf agrega token en formularios POST.
 }
}
