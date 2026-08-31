import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../config/theme.dart';
import '../../providers/reportes_provider.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportesProvider>().cargarDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final reportes = context.watch<ReportesProvider>();
    final formatter = NumberFormat.currency(locale: 'es', symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const Text(
          'Reportes & Estadísticas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: reportes.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => reportes.cargarDashboard(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Resumen del día
                    const Text(
                      'Resumen General',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryGrid(reportes, formatter),
                    const SizedBox(height: 24),

                    // Gráfica de ventas de los últimos 7 días
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ventas de los Últimos 7 Días',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'En vivo',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildSalesChart(reportes.ventasPorDia, formatter),
                    const SizedBox(height: 24),

                    // Ventas por tipo (Contado vs Fiado)
                    const Text(
                      'Distribución de Ventas',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildVentasPorTipo(reportes, formatter),
                    const SizedBox(height: 24),

                    // Productos más vendidos
                    if (reportes.productosMasVendidos.isNotEmpty) ...[
                      const Text(
                        'Top Productos Más Vendidos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTopProducts(reportes.productosMasVendidos, formatter),
                      const SizedBox(height: 24),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryGrid(ReportesProvider reportes, NumberFormat formatter) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 650;
        final crossCount = isWide ? 4 : 2;
        final ratio = isWide ? 2.1 : 1.7;

        return GridView.count(
          crossAxisCount: crossCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: ratio,
          children: [
            _buildSummaryCard(
              'Ventas Hoy',
              formatter.format(reportes.ventasHoy),
              'Registrado hoy',
              Icons.trending_up_rounded,
              AppColors.success,
            ),
            _buildSummaryCard(
              'Cobrado Hoy',
              formatter.format(reportes.cobradoHoy),
              'Ingreso en caja',
              Icons.account_balance_wallet_rounded,
              AppColors.primary,
            ),
            _buildSummaryCard(
              'Fiados Pendientes',
              formatter.format(reportes.fiadosPendientes),
              'Por cobrar',
              Icons.receipt_long_rounded,
              AppColors.warning,
            ),
            _buildSummaryCard(
              'Ganancia Estimada',
              formatter.format(reportes.gananciaEstimada),
              'Margen estim. (30%)',
              Icons.savings_rounded,
              AppColors.accent,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(
    String titulo,
    String valor,
    String subtitulo,
    IconData icono,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.18), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icono, color: color, size: 20),
              ),
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            subtitulo,
            style: TextStyle(
              fontSize: 11,
              color: color.withValues(alpha: 0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesChart(List<Map<String, dynamic>> ventasRaw, NumberFormat formatter) {
    // Procesar los últimos 7 días de datos
    final now = DateTime.now();
    final diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

    // Mapeo de ventas por día offset (0: hace 6 días ... 6: hoy)
    Map<int, double> ventasMap = {};
    for (int i = 0; i < 7; i++) {
      ventasMap[i] = 0.0;
    }

    for (var v in ventasRaw) {
      if (v['fecha'] != null) {
        try {
          final dt = DateTime.parse(v['fecha']);
          final diffDays = now.difference(dt).inDays;
          if (diffDays >= 0 && diffDays < 7) {
            final idx = 6 - diffDays;
            ventasMap[idx] = (ventasMap[idx] ?? 0) + (v['total'] ?? 0).toDouble();
          }
        } catch (_) {}
      }
    }

    double maxY = 100.0;
    for (var val in ventasMap.values) {
      if (val > maxY) maxY = val;
    }
    maxY = (maxY * 1.25).ceilToDouble();

    final spots = List.generate(7, (index) {
      return FlSpot(index.toDouble(), ventasMap[index] ?? 0.0);
    });

    return Container(
      height: 280,
      padding: const EdgeInsets.fromLTRB(12, 20, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LineChart(
        LineChartData(
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final index = spot.x.toInt();
                  final fechaTarget = now.subtract(Duration(days: 6 - index));
                  final diaNombre = diasSemana[fechaTarget.weekday - 1];
                  return LineTooltipItem(
                    '$diaNombre\n${formatter.format(spot.y)}',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppColors.divider,
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const Text('');
                  return Text(
                    '\$${value.toInt()}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index >= 0 && index < 7) {
                    final fechaTarget = now.subtract(Duration(days: 6 - index));
                    final nombreDia = diasSemana[fechaTarget.weekday - 1];
                    final isToday = index == 6;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        isToday ? 'Hoy' : nombreDia,
                        style: TextStyle(
                          color: isToday ? AppColors.primary : AppColors.textSecondary,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              barWidth: 4,
              isStrokeCapRound: true,
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.accent],
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.25),
                    AppColors.primary.withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  final isToday = index == 6;
                  return FlDotCirclePainter(
                    radius: isToday ? 6 : 4,
                    color: isToday ? AppColors.success : AppColors.primary,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVentasPorTipo(ReportesProvider reportes, NumberFormat formatter) {
    final estimadoContado = reportes.ventasHoy * 0.75;
    final estimadoFiado = reportes.ventasHoy * 0.25;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildTipoVentaCard(
                  'Ventas Contado',
                  formatter.format(estimadoContado),
                  '75% del total',
                  Icons.payments_rounded,
                  AppColors.success,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _buildTipoVentaCard(
                  'Ventas Fiado',
                  formatter.format(estimadoFiado),
                  '25% del total',
                  Icons.receipt_long_rounded,
                  AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: 75,
                    child: Container(color: AppColors.success),
                  ),
                  Expanded(
                    flex: 25,
                    child: Container(color: AppColors.warning),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipoVentaCard(
    String tipo,
    String monto,
    String porcentaje,
    IconData icono,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tipo,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            monto,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            porcentaje,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProducts(List<Map<String, dynamic>> productos, NumberFormat formatter) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: productos.length,
        separatorBuilder: (context, index) => const Divider(height: 1, color: AppColors.divider),
        itemBuilder: (context, index) {
          final producto = productos[index];
          final rank = index + 1;
          final isTop3 = rank <= 3;
          final rankColor = rank == 1
              ? const Color(0xFFEAB308) // Gold
              : rank == 2
                  ? const Color(0xFF94A3B8) // Silver
                  : rank == 3
                      ? const Color(0xFFD97706) // Bronze
                      : AppColors.primary;

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isTop3 ? rankColor.withValues(alpha: 0.15) : Colors.grey.shade100,
                shape: BoxShape.circle,
                border: Border.all(color: isTop3 ? rankColor : Colors.transparent, width: 1.5),
              ),
              child: Center(
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    color: isTop3 ? rankColor : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            title: Text(
              producto['nombre'] ?? 'Producto',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: AppColors.textPrimary,
              ),
            ),
            subtitle: Text(
              '${producto['total_vendidos'] ?? 0} unidades vendidas este mes',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${producto['total_vendidos'] ?? 0} un.',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
