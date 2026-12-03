ns create tareas-app --template @nativescript/template-drawer-navigation-ng
Set-Location -Path "tareas-app"

New-Item -ItemType Directory -Force -Path "src/app/services", "src/app/tareas", "App_Resources/Android/src/main/res/drawable", "App_Resources/iOS" | Out-Null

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
  private lista: Tarea[] = [
    {
      id: 1,
      titulo: 'Pedir repuestos del escritorio',
      completada: true,
      prioridad: 'Media',
      notas: 'Revisar medidas antes de confirmar el pedido.',
    },
    {
      id: 2,
      titulo: 'Terminar apuntes de redes',
      completada: false,
      prioridad: 'Alta',
      notas: 'Repasar los diagramas de subredes y rutas.',
    },
    {
      id: 3,
      titulo: 'Ordenar fotos del viaje',
      completada: false,
      prioridad: 'Baja',
      notas: 'Separar las mejores para respaldar en la nube.',
    },
  ];

  getTareas(): Tarea[] {
    return this.lista;
  }

  getTarea(id: number): Tarea | undefined {
    return this.lista.find((item) => item.id === id);
  }
}
'@ | Set-Content -Path "src/app/services/tareas.service.ts" -Encoding UTF8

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
  etiquetaSistema = 'Multiplataforma';

  constructor(
    private tareasService: TareasService,
    private router: RouterExtensions
  ) {}

  ngOnInit(): void {
    this.tareas = this.tareasService.getTareas();

    // Ajuste puntual solo cuando corre en Android
    if (isAndroid) {
      this.etiquetaSistema = 'Android';
    }
  }

  abrirMenu(): void {
    const drawer = <RadSideDrawer>Application.getRootView();
    drawer.showDrawer();
  }

  verDetalle(tarea: Tarea): void {
    this.router.navigate(['/tareas/detalle', tarea.id]);
  }
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.ts" -Encoding UTF8

@'
<ActionBar title="Mis tareas">
  <NavigationButton text="Menú" icon="res://menu" (tap)="abrirMenu()"></NavigationButton>
</ActionBar>

<ScrollView>
  <StackLayout class="p-16">
    <Label [text]="etiquetaSistema" class="etiqueta-os m-b-12"></Label>
    <StackLayout *ngFor="let tarea of tareas" class="caja-tarea p-14 m-b-12" (tap)="verDetalle(tarea)">
      <GridLayout columns="auto, *, auto">
        <Image col="0" src="res://icono_tarea" width="24" height="24" class="m-r-10"></Image>
        <Label col="1" [text]="tarea.titulo" class="nombre-tarea"></Label>
        <Label col="2" [text]="tarea.prioridad" class="nivel-prioridad"></Label>
      </GridLayout>
      <Label [text]="tarea.completada ? 'Hecha' : 'Por hacer'" class="estado-texto m-t-6"></Label>
    </StackLayout>
  </StackLayout>
</ScrollView>
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.html" -Encoding UTF8

@'
.caja-tarea {
  background-color: #ffffff;
  border-width: 1;
  border-color: #dcdcdc;
}
.nombre-tarea {
  font-size: 16;
  font-weight: bold;
}
.nivel-prioridad {
  font-size: 13;
}
.estado-texto {
  font-size: 12;
  color: #666666;
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.css" -Encoding UTF8

@'
.caja-tarea {
  border-radius: 4;
  border-color: #2e7d32;
}
.etiqueta-os {
  color: #2e7d32;
  font-weight: bold;
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.android.css" -Encoding UTF8

@'
.caja-tarea {
  border-radius: 12;
  border-color: #007aff;
}
.etiqueta-os {
  color: #007aff;
  font-weight: bold;
}
'@ | Set-Content -Path "src/app/tareas/lista-tareas.component.ios.css" -Encoding UTF8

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
    private router: RouterExtensions,
    private tareasService: TareasService
  ) {}

  ngOnInit(): void {
    const id = Number(this.route.snapshot.paramMap.get('id'));
    this.tarea = this.tareasService.getTarea(id);
  }

  regresar(): void {
    this.router.back();
  }
}
'@ | Set-Content -Path "src/app/tareas/detalle-tarea.component.ts" -Encoding UTF8

@'
<ActionBar [title]="tarea ? tarea.titulo : 'Detalle'">
  <NavigationButton text="Atrás" (tap)="regresar()"></NavigationButton>
</ActionBar>

<StackLayout *ngIf="tarea" class="p-16">
  <Label [text]="'Prioridad: ' + tarea.prioridad" class="m-b-8"></Label>
  <Label [text]="'Estado: ' + (tarea.completada ? 'Hecha' : 'Por hacer')" class="m-b-12"></Label>
  <Label [text]="tarea.notas" textWrap="true"></Label>
</StackLayout>
'@ | Set-Content -Path "src/app/tareas/detalle-tarea.component.html" -Encoding UTF8