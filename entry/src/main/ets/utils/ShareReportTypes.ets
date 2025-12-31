export interface ShareReportHeader {
  title: string;
  subtitle: string;
  avatar?: string;
}

export interface ShareReportOverview {
  year: number;
  month: number;
  monthLabel: string;
  workHours: string;
  totalIncome: string;
  averageIncome: string;
}

export interface ShareReportChartData {
  categories: string[];
  incomeSeries: number[];
}

export interface ShareReportTableItem {
  name: string;
  iconName: string;
  wage: string;
  minutes: string;
  income: string;
}

export interface ShareReportData {
  header: ShareReportHeader;
  overview: ShareReportOverview;
  chart: ShareReportChartData;
  services: ShareReportTableItem[];
}


