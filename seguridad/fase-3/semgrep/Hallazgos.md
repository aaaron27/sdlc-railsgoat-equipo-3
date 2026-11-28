| ... | Detalle |
| --- | --- |
| Herramienta | Semgrep |
| Regla | seguridad.fase-3.semgrep.idor-busqueda-directa-usuario |
| Severidad | Alta (Error/Blocking) |
| Estandar | Req [#13](https://github.com/aaaron27/sdlc-railsgoat-equipo-3/issues/13) |
| Estado | Abierto |

```text
    app/app/controllers/admin_controller.rb
   ❯❯❱ seguridad.fase-3.semgrep.idor-busqueda-directa-usuario
          ❰❰ Blocking ❱❱
          Búsqueda directa de registro mediante params[:id] o params[:user_id] sin validar pertenencia al     
          usuario autenticado (current_user). Esto vulnera el requerimiento #13 (ASVS 8.2.2) y permite ataques
          IDOR.                                                                                               
                                                                                                              
           34┆ user = User.find_by_id(params[:admin_id])
            ⋮┆----------------------------------------
           56┆ user = User.find_by(id: params[:admin_id])
                                                                  
    app/app/controllers/api/v1/mobile_controller.rb
   ❯❯❱ seguridad.fase-3.semgrep.idor-busqueda-directa-usuario
          ❰❰ Blocking ❱❱
          Búsqueda directa de registro mediante params[:id] o params[:user_id] sin validar pertenencia al     
          usuario autenticado (current_user). Esto vulnera el requerimiento #13 (ASVS 8.2.2) y permite ataques
          IDOR.                                                                                               
                                                                                                              
           11┆ respond_with model.find(params[:id]).to_json
                                                        
    app/app/controllers/pay_controller.rb
   ❯❯❱ seguridad.fase-3.semgrep.idor-busqueda-directa-usuario
          ❰❰ Blocking ❱❱
          Búsqueda directa de registro mediante params[:id] o params[:user_id] sin validar pertenencia al     
          usuario autenticado (current_user). Esto vulnera el requerimiento #13 (ASVS 8.2.2) y permite ataques
          IDOR.                                                                                               
                                                                                                              
           29┆ pay = Pay.find_by_id(params[:id])
                                                              
    app/app/controllers/work_info_controller.rb
   ❯❯❱ seguridad.fase-3.semgrep.idor-busqueda-directa-usuario
          ❰❰ Blocking ❱❱
          Búsqueda directa de registro mediante params[:id] o params[:user_id] sin validar pertenencia al     
          usuario autenticado (current_user). Esto vulnera el requerimiento #13 (ASVS 8.2.2) y permite ataques
          IDOR.                                                                                               
                                                                                                              
            4┆ @user = User.find_by(id: params[:user_id])
```