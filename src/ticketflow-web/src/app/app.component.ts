import { Component, OnInit, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { HttpClient } from '@angular/common/http';

interface RuntimeConfig {
  environmentLabel: string;
  bannerMessage: string;
}

interface VersionInfo {
  version: string;
  slot: string;
  schemaPhase: string;
  gitSha: string;
}

interface OrderDto {
  id: number;
  eventTitle: string;
  customerName: string;
  quantity: number;
  unitPrice: number;
  totalAmount: number;
  createdAtUtc: string;
  servedBySlot: string;
  servedByVersion: string;
}

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
    <div class="container">
      <h1>TicketFlow Orders — L09 Expand-Contract Lab</h1>
      <div>
        <span class="badge badge-env">{{ config.environmentLabel }}</span>
        <span class="badge" [ngClass]="versionInfo?.slot === 'green' ? 'badge-green' : 'badge-blue'">
          SLOT: {{ (versionInfo?.slot || 'loading') | uppercase }}
        </span>
        <span class="badge badge-env">VERSION: {{ versionInfo?.version || '...' }}</span>
        <span class="badge badge-env">SCHEMA: {{ versionInfo?.schemaPhase || '...' }}</span>
      </div>
      <p>{{ config.bannerMessage }}</p>

      <div class="card">
        <h3>Create Order (v1.0.0 CustomerName Contract)</h3>
        <form (ngSubmit)="createOrder()">
          <input [(ngModel)]="eventTitle" name="eventTitle" placeholder="Event Title" required />
          <input [(ngModel)]="customerName" name="customerName" placeholder="Customer Full Name" required />
          <input [(ngModel)]="quantity" name="quantity" type="number" min="1" style="width:70px" required />
          <input [(ngModel)]="unitPrice" name="unitPrice" type="number" min="1" step="0.5" style="width:90px" required />
          <button type="submit">Create Order</button>
          <button type="button" (click)="refresh()" style="background:#475569">Refresh</button>
        </form>
        <p *ngIf="statusMsg" style="margin-top:8px; color:#38bdf8">{{ statusMsg }}</p>
      </div>

      <div class="card">
        <h3>Live Orders in SQL Server (Total: {{ orders.length }})</h3>
        <table>
          <thead>
            <tr>
              <th>ID</th>
              <th>Event</th>
              <th>Customer Name</th>
              <th>Qty</th>
              <th>Total</th>
              <th>Served By</th>
            </tr>
          </thead>
          <tbody>
            <tr *ngFor="let o of orders">
              <td>{{ o.id }}</td>
              <td>{{ o.eventTitle }}</td>
              <td>{{ o.customerName }}</td>
              <td>{{ o.quantity }}</td>
              <td>\${{ o.totalAmount | number:'1.2-2' }}</td>
              <td>{{ o.servedBySlot }} ({{ o.servedByVersion }})</td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  `
})
export class AppComponent implements OnInit {
  private readonly http = inject(HttpClient);

  config: RuntimeConfig = { environmentLabel: 'LOCAL', bannerMessage: 'Loading runtime config...' };
  versionInfo?: VersionInfo;
  orders: OrderDto[] = [];
  eventTitle = 'Zero-Downtime Conf 2026';
  customerName = 'Mona Khaled';
  quantity = 2;
  unitPrice = 75;
  statusMsg = '';

  ngOnInit(): void {
    // Build-Once Runtime Config loaded from mounted /assets/config.json
    this.http.get<RuntimeConfig>('/assets/config.json').subscribe({
      next: cfg => this.config = cfg,
      error: () => this.config = { environmentLabel: 'UNKNOWN', bannerMessage: 'Runtime config missing' }
    });
    this.refresh();
  }

  refresh(): void {
    this.http.get<VersionInfo>('/api/version').subscribe({ next: v => this.versionInfo = v });
    this.http.get<OrderDto[]>('/api/orders').subscribe({ next: list => this.orders = list });
  }

  createOrder(): void {
    this.statusMsg = 'Submitting...';
    this.http.post<OrderDto>('/api/orders', {
      eventTitle: this.eventTitle,
      customerName: this.customerName,
      quantity: Number(this.quantity),
      unitPrice: Number(this.unitPrice)
    }).subscribe({
      next: created => {
        this.statusMsg = `Created Order #${created.id} via ${created.servedBySlot} (${created.servedByVersion})`;
        this.refresh();
      },
      error: err => {
        this.statusMsg = `Error creating order: ${err.status}`;
      }
    });
  }
}
