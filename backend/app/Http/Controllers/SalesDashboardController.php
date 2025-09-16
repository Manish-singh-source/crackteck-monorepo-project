<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;

class SalesDashboardController extends Controller
{
    /**
     * Get sales dashboard SDUI data
     * 
     * @param Request $request
     * @return JsonResponse
     */
    public function getDashboardSdui(Request $request): JsonResponse
    {
        try {
            // Validate role requirement
            if (!$request->has('role') || $request->input('role') !== 'sales') {
                return response()->json([
                    'error' => 'INVALID_ROLE',
                    'message' => 'Sales role required for dashboard access'
                ], 403);
            }

            // For testing, use a mock user ID if not authenticated
            $user = Auth::user();
            $userId = $user ? $user->id : 1; // Default to user ID 1 for testing

            Log::info('Sales Dashboard SDUI requested', [
                'user_id' => $userId,
                'role' => $request->input('role')
            ]);

            // Get sample task data (will be replaced with real data)
            $tasks = $this->getSampleTasks();
            
            // Get sales overview data
            $salesData = $this->getSalesOverviewData($userId);

            // Build SDUI response
            $sduiData = [
                'type' => 'screen',
                'props' => [
                    'title' => 'Sales Dashboard',
                    'backgroundColor' => '#FFFFFF'
                ],
                'children' => [
                    // App Bar
                    [
                        'type' => 'app_bar',
                        'props' => [
                            'logo' => 'asset://logo.png',
                            'show_badge' => true,
                            'badge_count' => 3
                        ]
                    ],
                    // Today's Task Section
                    [
                        'type' => 'section_header',
                        'props' => [
                            'title' => "Today's Task",
                            'cta' => [
                                'label' => 'View All',
                                'route' => '/sales/tasks'
                            ]
                        ]
                    ],
                    // Task Cards Horizontal List
                    [
                        'type' => 'hlist',
                        'props' => [
                            'spacing' => 12
                        ],
                        'children' => $tasks
                    ],
                    // Sales Overview Section
                    [
                        'type' => 'section_header',
                        'props' => [
                            'title' => 'Sales Overview'
                        ]
                    ],
                    // Donut Chart
                    [
                        'type' => 'donut_chart',
                        'props' => [
                            'target' => $salesData['target'],
                            'achieved' => $salesData['achieved'],
                            'date' => $salesData['date']
                        ]
                    ],
                    // Details Button
                    [
                        'type' => 'button',
                        'props' => [
                            'label' => 'Details',
                            'style' => 'primary',
                            'route' => '/sales/details'
                        ]
                    ],
                    // Bottom Navigation
                    [
                        'type' => 'bottom_nav',
                        'props' => [
                            'items' => [
                                [
                                    'icon' => 'home',
                                    'label' => 'Home',
                                    'route' => '/sales/dashboard'
                                ],
                                [
                                    'icon' => 'expand_less',
                                    'label' => 'More',
                                    'action' => 'toggle_more'
                                ],
                                [
                                    'icon' => 'person',
                                    'label' => 'Profile',
                                    'route' => '/profile'
                                ]
                            ],
                            'more_items' => [
                                [
                                    'icon' => 'leads',
                                    'label' => 'Leads',
                                    'route' => '/sales/leads'
                                ],
                                [
                                    'icon' => 'follow_up',
                                    'label' => 'Follow-Up',
                                    'route' => '/sales/followups'
                                ],
                                [
                                    'icon' => 'expand_more',
                                    'label' => 'Less',
                                    'action' => 'toggle_less'
                                ],
                                [
                                    'icon' => 'handshake',
                                    'label' => 'Meeting',
                                    'route' => '/sales/meetings'
                                ],
                                [
                                    'icon' => 'table',
                                    'label' => 'Quotation',
                                    'route' => '/sales/quotations'
                                ]
                            ]
                        ]
                    ]
                ]
            ];

            return response()->json($sduiData);

        } catch (\Exception $e) {
            Log::error('Sales Dashboard SDUI error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'error' => 'DASHBOARD_ERROR',
                'message' => 'Failed to load dashboard data'
            ], 500);
        }
    }

    /**
     * Get sample task data
     * 
     * @return array
     */
    private function getSampleTasks(): array
    {
        return [
            [
                'type' => 'task_card',
                'props' => [
                    'kind' => 'Meeting',
                    'lead_id' => 'L-001',
                    'meeting_id' => 'M-001',
                    'name' => 'Khushi Yadav',
                    'email' => 'example@x.com',
                    'date' => '2025-04-02',
                    'time' => '11:00 AM',
                    'status' => 'Pending',
                    'notes' => 'Interested in Mac',
                    'on_view' => [
                        'action' => 'open_task_detail',
                        'task_id' => 101
                    ]
                ]
            ],
            [
                'type' => 'task_card',
                'props' => [
                    'kind' => 'Follow-Up',
                    'lead_id' => 'L-002',
                    'meeting_id' => 'M-002',
                    'name' => 'Rahul Sharma',
                    'email' => 'rahul@example.com',
                    'date' => '2025-04-02',
                    'time' => '2:00 PM',
                    'status' => 'Pending',
                    'notes' => 'Follow up on proposal',
                    'on_view' => [
                        'action' => 'open_task_detail',
                        'task_id' => 102
                    ]
                ]
            ]
        ];
    }

    /**
     * Get sales overview data
     * 
     * @param int $userId
     * @return array
     */
    private function getSalesOverviewData(int $userId): array
    {
        // Sample data - will be replaced with real database queries
        return [
            'target' => 10000,
            'achieved' => 9000,
            'date' => '28-06-25'
        ];
    }

    /**
     * Get task details by ID
     * 
     * @param Request $request
     * @param int $taskId
     * @return JsonResponse
     */
    public function getTaskDetails(Request $request, int $taskId): JsonResponse
    {
        try {
            // Validate role requirement
            if (!$request->has('role') || $request->input('role') !== 'sales') {
                return response()->json([
                    'error' => 'INVALID_ROLE',
                    'message' => 'Sales role required for task access'
                ], 403);
            }

            Log::info('Task details requested', [
                'task_id' => $taskId,
                'user_id' => Auth::id()
            ]);

            // Sample task detail data
            $taskDetail = [
                'lead_id' => 'L-001',
                'meeting_id' => 'M-001',
                'name' => 'Khushi Yadav',
                'title' => 'example@x.com',
                'date' => '02/04/2025',
                'time' => '11:00 AM',
                'status' => 'Pending',
                'type' => 'Interested in Mac',
                'location' => 'Interested in Mac',
                'agenda' => 'Interested in Mac',
                'follow_up_task' => 'Interested in Mac',
                'attachments' => ''
            ];

            return response()->json($taskDetail);

        } catch (\Exception $e) {
            Log::error('Task details error', [
                'task_id' => $taskId,
                'error' => $e->getMessage()
            ]);

            return response()->json([
                'error' => 'TASK_ERROR',
                'message' => 'Failed to load task details'
            ], 500);
        }
    }

    /**
     * Get unread notifications count
     * 
     * @param Request $request
     * @return JsonResponse
     */
    public function getNotificationsCount(Request $request): JsonResponse
    {
        try {
            $user = Auth::user();
            
            // Sample count - will be replaced with real database query
            $count = 3;

            Log::info('Notifications count requested', [
                'user_id' => $user->id,
                'count' => $count
            ]);

            return response()->json(['count' => $count]);

        } catch (\Exception $e) {
            Log::error('Notifications count error', [
                'error' => $e->getMessage()
            ]);

            return response()->json([
                'error' => 'NOTIFICATIONS_ERROR',
                'message' => 'Failed to get notifications count'
            ], 500);
        }
    }
}
