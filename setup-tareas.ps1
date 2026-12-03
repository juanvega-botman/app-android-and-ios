# Crea el proyecto base desde template-drawer-navigation-ng
ns create tareas-app --template @nativescript/template-drawer-navigation-ng
Set-Location -Path "tareas-app"

# Crea carpetas necesarias
New-Item -ItemType Directory -Force -Path "src/app/services", "src/app/tareas", "App_Resources/Android/src/main/res/drawable", "App_Resources/iOS" | Out-Null

# 1. Servicio global (Requisito 6)
@'
import { Injectable } from '@angular/core';

export interface Tarea {
  id: number;
  titulo: string;
  completada: boolean;
  prioridad: 'Alta' | 'Media' | 'Baja';
  notas: string;
}

@Injectable({
  providedIn: 'root',
})
export class TareasService {
  private tareas: Tarea[] = [
    {
      id: 1,
      titulo: 'Configurar repositorio en GitHub',
      completada: true,
      prioridad: 'Alta',
      notas: 'Proyecto basado en template-drawer-navigation-ng.',
    },
    {
      id: 2,
      titulo: 'Verificar estilos Android e iOS',
      completada: false,
      prioridad: 'Media',
      notas: 'Comprobar archivos .android.css y .ios.css.',
    },
    {
      id: 3,
      titulo: 'Completar entrega en Coursera',
      completada: false,
      prioridad: 'Baja',
      notas: 'Subir enlace del repositorio público.',
    },
  ];

  obtenerTareas(): Tarea[] {
    return this.tareas;
  }

  obtenerTareaPorId(id: number): Tarea | undefined {
    return this.tareas.find((t) => t.id === id);
  }
}
'@ | Set-Content -Path "src/app/services/tareas.service.ts" -Encoding UTF8

# 2. Submódulo de ruteo del feature (Requisito 4)
@'
import { NgModule } from '@angular/core';
import { Routes } from '@angular/router';
import { NativeScriptRouterModule } from '@nativescript/angular';
import { ListaTareasComponent } from './lista-tareas.component';
import { DetalleTareaComponent } from './detalle-tarea.component';

const routes: Routes = [
  { path: '', component: ListaTareasComponent },
  { path: 'detalle/:id', component: DetalleTareaComponent },
];

@NgModule({
  imports: [NativeScriptRouterModule.forChild(routes)],
  exports: [NativeScriptRouterModule],
})
export class TareasRoutingModule {}
'@ | Set-Content -Path "src/app/tareas/tareas-routing.module.ts" -Encoding UTF8

# 3. Módulo de funcionalidad / feature (Requisito 3)
@'
import { NgModule, NO_ERRORS_SCHEMA } from '@angular/core';
import { NativeScriptCommonModule } from '@nativescript/angular';
import { TareasRoutingModule } from './tareas-routing.module';
import { ListaTareasComponent } from './lista-tareas.component';
import { DetalleTareaComponent } from './detalle-tarea.component';

@NgModule({
  imports: [NativeScriptCommonModule, TareasRoutingModule],
  declarations: [ListaTareasComponent, DetalleTareaComponent],
  schemas: [NO_ERRORS_SCHEMA],
})
export class TareasModule {}
'@ | Set-Content -Path "src/app/tareas/tareas.module.ts" -Encoding UTF8

# 4. Componente 1 TS: *ngFor + lógica exclusiva Android (Requisitos 2, 7 y 10)
@'
import { Component, OnInit } from '@angular/core';
import { RouterExtensions } from '@nativescript/angular';
import { isAndroid, Application } from '@nativescript/core';
import { RadSideDrawer } from 'nativescript-ui-sidedrawer';
import { Tarea, TareasService } from '../services/tareas.service';

@Component({
  selector: 'ns-lista-tareas',
  templateUrl: './lista-tareas.component.html',
  styleUrls: ['./lista-tareas.component.css'],
})
export class ListaTareasComponent implements OnInit {
  tareas: Tarea[] = [];
  mensajePlataforma = 'Vista general';

  constructor(
    private tareasService: TareasService,
    private routerExtensions: RouterExtensions
  ) {}

  ngOnInit(): void {
    this.tareas = this.tareasService.obtenerTareas();
    if (isAndroid) {
      this.mensajePlataforma = 'Modo Android activo';
    }
  }

  onDrawerButtonTap(): void {
    const sideDrawer = <RadSideDrawer>Application.getRootView();
    sideDrawer.showDrawer();
  }

  irADetalle(tarea: Tarea): void {
    this.routerExtensions.navigate(['/tareas/detalle', tarea.id]);
  }
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.ts" -Encoding UTF8

# 5. Componente 1 HTML: *ngFor e ícono en App_Resources (Requisitos 7 y 9)
@'
<ActionBar title="Tareas">
  <NavigationButton text="Menú" icon="res://menu" (tap)="onDrawerButtonTap()"></NavigationButton>
</ActionBar>

<ScrollView>
  <StackLayout class="p-16">
    <Label [text]="mensajePlataforma" class="badge-plataforma m-b-12"></Label>
    <StackLayout *ngFor="let tarea of tareas" class="tarjeta-tarea p-14 m-b-12" (tap)="irADetalle(tarea)">
      <GridLayout columns="auto, *, auto">
        <Image col="0" src="res://icono_tarea" width="24" height="24" class="m-r-10"></Image>
        <Label col="1" [text]="tarea.titulo" class="titulo-tarea"></Label>
        <Label col="2" [text]="tarea.prioridad" class="prioridad-tarea"></Label>
      </GridLayout>
      <Label [text]="tarea.completada ? 'Completada' : 'Pendiente'" class="estado-tarea m-t-6"></Label>
    </StackLayout>
  </StackLayout>
</ScrollView>
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.html" -Encoding UTF8

# 6. Estilos CSS base y específicos por plataforma (Requisito 8)
@'
.tarjeta-tarea {
  background-color: #ffffff;
  border-width: 1;
  border-color: #dddddd;
}
.titulo-tarea {
  font-size: 16;
  font-weight: bold;
}
.prioridad-tarea {
  font-size: 13;
}
.estado-tarea {
  font-size: 12;
  color: #666666;
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.css" -Encoding UTF8

@'
.tarjeta-tarea {
  border-radius: 4;
  border-color: #2e7d32;
}
.badge-plataforma {
  color: #2e7d32;
  font-weight: bold;
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.android.css" -Encoding UTF8

@'
.tarjeta-tarea {
  border-radius: 12;
  border-color: #007aff;
}
.badge-plataforma {
  color: #007aff;
  font-weight: bold;
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.ios.css" -Encoding UTF8

# 7. Componente 2 TS y HTML: Detalle de tarea (Requisito 2)
@'
import { Component, OnInit } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { RouterExtensions } from '@nativescript/angular';
import { Tarea, TareasService } from '../services/tareas.service';

@Component({
  selector: 'ns-detalle-tarea',
  templateUrl: './detalle-tarea.component.html',
})
export class DetalleTareaComponent implements OnInit {
  tarea?: Tarea;

  constructor(
    private route: ActivatedRoute,
    private routerExtensions: RouterExtensions,
    private tareasService: TareasService
  ) {}

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    this.tarea = this.tareasService.obtenerTareaPorId(id);
  }

  volver(): void {
    this.routerExtensions.back();
  }
}
'@ | Set-Content -Path "src/app/tareas/detalle-tarea.component.ts" -Encoding UTF8

@'
<ActionBar [title]="tarea ? tarea.titulo : 'Detalle de tarea'">
  <NavigationButton text="Volver" (tap)="volver()"></NavigationButton>
</ActionBar>

<StackLayout *ngIf="tarea" class="p-16">
  <Label [text]="'Prioridad: ' + tarea.prioridad" class="m-b-8"></Label>
  <Label [text]="'Estado: ' + (tarea.completada ? 'Completada' : 'Pendiente')" class="m-b-12"></Label>
  <Label [text]="tarea.notas" textWrap="true"></Label>
</StackLayout>
'@ | Set-Content -Path "src/app/tareas/detalle-tarea.component.html" -Encoding UTF8